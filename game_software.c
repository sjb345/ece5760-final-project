///////////////////////////////////////
/// 640x480 version! 16-bit color
/// This code will segfault the original
/// DE1 computer
/// compile with
/// gcc mandelbrot_vga.c -o gr -O2 -lm
///
///////////////////////////////////////
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <fcntl.h>
#include <sys/types.h>
#include <sys/ipc.h> 
#include <sys/shm.h> 
#include <sys/mman.h>
#include <sys/time.h> 
#include <math.h>
#include <string.h>
//#include "address_map_arm_brl4.h"

// network stuff
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>  /* IP address conversion stuff */
#include <netdb.h> 


#include <stdbool.h>
#include <stdint.h>

// threads
#include <pthread.h>


//AUDIO STUFF

#include <string.h>
#include <sys/mman.h>

#define SDRAM_BASE   0xC0000000
#define SDRAM_SPAN   0x04000000
#define AUDIO_OFFSET 0x00010000  // where in SDRAM to put audio — must match Verilog AUDIO_START

#define CHUNK_SIZE  1024
#define PRINT_EVERY 64



// add this global near the other volatile pointers at the top
volatile uint16_t* sdram_audio_base = NULL;

int fd;

// call this AFTER fd is opened in main, just like the lw_pio mapping

void init_sdram_audio() {
    sdram_audio_base = (volatile uint16_t*)mmap(
        NULL, SDRAM_SPAN,
        PROT_READ | PROT_WRITE,
        MAP_SHARED, fd, SDRAM_BASE
    );
    if (sdram_audio_base == MAP_FAILED) {
        printf("ERROR: mmap sdram failed\n");
        sdram_audio_base = NULL;
    }
}

int load_wav_to_sdram(const char* wav_filename) {
    printf("load_wav_to_sdram called\n");
    fflush(stdout);

    if (!sdram_audio_base) { printf("ERROR: sdram not mapped\n"); return -1; }

    printf("Opening file: %s\n", wav_filename);
    fflush(stdout);

    FILE* wav = fopen(wav_filename, "rb");
    if (!wav) { perror("fopen wav"); return -1; }

    printf("File opened OK\n");
    fflush(stdout);

    uint8_t header[12];
    fread(header, 1, 12, wav);

    printf("Header read OK\n");
    fflush(stdout);

    if (memcmp(header, "RIFF", 4) != 0 || memcmp(header + 8, "WAVE", 4) != 0) {
        printf("ERROR: not a WAV file\n");
        fclose(wav); return -1;
    }

    printf("WAV magic OK\n");
    fflush(stdout);

    uint16_t num_channels = 0, bits_per_sample = 0;
    uint32_t sample_rate = 0, data_size = 0;
    char chunk_id[4];
    uint32_t chunk_size;

    printf("Scanning chunks...\n");
    fflush(stdout);

    while (fread(chunk_id, 1, 4, wav) == 4) {
        fread(&chunk_size, 4, 1, wav);
        printf("  chunk: %.4s size=%u\n", chunk_id, chunk_size);
        fflush(stdout);

        if (memcmp(chunk_id, "fmt ", 4) == 0) {
            uint8_t fmt[16];
            fread(fmt, 1, 16, wav);
            num_channels    = *(uint16_t*)(fmt + 2);
            sample_rate     = *(uint32_t*)(fmt + 4);
            bits_per_sample = *(uint16_t*)(fmt + 14);
            if (chunk_size > 16) fseek(wav, chunk_size - 16, SEEK_CUR);
            printf("  fmt: %uHz %uch %ubit\n", sample_rate, num_channels, bits_per_sample);
            fflush(stdout);
        }
        else if (memcmp(chunk_id, "data", 4) == 0) {
            data_size = chunk_size;
            printf("  data chunk found, header says size=%u\n", data_size);
            fflush(stdout);
            break;
        }
        else {
            fseek(wav, chunk_size, SEEK_CUR);
        }
    }

    if (data_size == 0) { printf("ERROR: no data chunk\n"); fclose(wav); return -1; }

    // check actual remaining bytes in file — header can lie
    long pos_before = ftell(wav);
    fseek(wav, 0, SEEK_END);
    long file_end = ftell(wav);
    fseek(wav, pos_before, SEEK_SET);
    long actual_bytes = file_end - pos_before;

    printf("Header claims %u bytes, file actually has %ld bytes remaining\n",
           data_size, actual_bytes);
    fflush(stdout);

    if ((uint32_t)actual_bytes < data_size) {
        printf("WARNING: header larger than file, using actual size\n");
        data_size = (uint32_t)actual_bytes;
    }

    printf("WAV: %u Hz, %u ch, %u-bit, %u bytes\n",
           sample_rate, num_channels, bits_per_sample, data_size);
    fflush(stdout);

    printf("About to malloc %u bytes\n", data_size);
    fflush(stdout);

    uint8_t* tmp = malloc(data_size);
    if (!tmp) { printf("ERROR: malloc failed\n"); fclose(wav); return -1; }

    printf("malloc OK, reading PCM data...\n");
    fflush(stdout);

    size_t bytes_read = fread(tmp, 1, data_size, wav);
    fclose(wav);

    printf("Read %zu bytes from file OK\n", bytes_read);
    fflush(stdout);

    printf("dst=%p sdram_audio_base=%p AUDIO_OFFSET=0x%08X\n",
           (uint8_t*)sdram_audio_base + AUDIO_OFFSET,
           (void*)sdram_audio_base, AUDIO_OFFSET);
    fflush(stdout);

    uint8_t* dst = (uint8_t*)sdram_audio_base + AUDIO_OFFSET;
    size_t remaining = bytes_read;
    size_t offset = 0;
    int chunk_num = 0;

    printf("Entering copy loop, total=%zu\n", remaining);
    fflush(stdout);

    while (remaining > 0) {
        size_t this_chunk = remaining < CHUNK_SIZE ? remaining : CHUNK_SIZE;
        memcpy(dst + offset, tmp + offset, this_chunk);
        offset    += this_chunk;
        remaining -= this_chunk;
        chunk_num++;
        usleep(500);

        if (chunk_num % PRINT_EVERY == 0) {
            printf("Copying... %zu / %zu bytes (%.1f%%)\n",
                   offset, bytes_read,
                   100.0f * (float)offset / (float)bytes_read);
            fflush(stdout);
        }
    }

    free(tmp);

    printf("Done! AUDIO_START=0x%05X AUDIO_END=0x%05X\n",
           AUDIO_OFFSET / 2,
           (AUDIO_OFFSET + (uint32_t)bytes_read) / 2);
    fflush(stdout);

    return 0;
}

// fpga addresses
//#include "address_map_arm_brl4.h"

// video display

// characters
#define FPGA_CHAR_BASE        0xC9000000 
#define FPGA_CHAR_END         0xC9001FFF
#define FPGA_CHAR_SPAN        0x00002000
/* Cyclone V FPGA devices */
#define HW_REGS_BASE          0xff200000
//#define HW_REGS_SPAN        0x00200000 
#define HW_REGS_SPAN          0x00005000 


#define FPGA_AXI_BASE 	0xC0000000
#define FPGA_AXI_SPAN   0x00001000



// lw bus; PIO
#define FPGA_LW_BASE 	0xff200000
#define FPGA_LW_SPAN	0x00001000

#define SCREEN_W       320
#define SCREEN_H       240
#define NEAR_PLANE     0.1f
#define SCREEN_MARGIN  32

uint32_t frame_counter; //increments every 1/60th of a second, never stops


// the light weight bus base
void *h2p_lw_virtual_base;


//busses for triangles:

//vertice busses
volatile unsigned int * lw_pio_v0 = NULL;
volatile unsigned int * lw_pio_v1 = NULL;
volatile unsigned int * lw_pio_v2 = NULL;

volatile unsigned int * lw_pio_triangle_data = NULL; //color and tag

//ps2 keyboard busses

volatile unsigned int * lw_pio_ps2 = NULL; //keyboard input

//frame sync

volatile unsigned int * lw_pio_frame_sync = NULL; //keyboard input



volatile unsigned int * lw_pio_audio_addr_start = NULL;
volatile unsigned int * lw_pio_audio_addr_end   = NULL;
volatile unsigned int * lw_pio_audio_vol        = NULL;

uint8_t input_w;
uint8_t input_a;
uint8_t input_s;
uint8_t input_d;
uint8_t input_q;
uint8_t input_e;
uint8_t input_x;
uint8_t input_space;
uint8_t prev_q = 0;
uint8_t prev_e = 0;
// /dev/mem file id

// measure time
struct timeval t1, t2;
double elapsedTime;

//GameObject Initalization Stuff
#define MAX_OBJECTS 64
//object 0 = player
//objects 1-4 = enemy ships
//objects 5-8 = enemy swoopers
//objects 9-16 = bullets
//objects 17-24 = enemy bullets
//objects 25-28 = big buildings
//objects 29-32 = ground planes
// object 33 = explosion
// object 34 = shield
//35-39 are rings
//objects 40-49 more enemy ships


uint8_t player_bullet_pointer = 9; //tracks what bullet we will instantiate next
uint8_t ground_plane_pointer = 29; //tracks what ground plane we will instantiate next
uint8_t big_buildings_pointer = 25; //tracks what big building we will instantiate next


typedef struct {
    int16_t v0_x, v0_y;
    int16_t v1_x, v1_y;
    int16_t v2_x, v2_y;
    int16_t color;
    int16_t tag;
	int16_t depth;
} Triangle2D;


//enumerator for tags
typedef enum {
	non_use,
    OBJ_PLAYER,
    OBJ_ENEMY_SHIP,
    OBJ_ENEMY_SWOOPER,
    OBJ_BULLET_PLAYER,
    OBJ_BULLET_ENEMY,
    OBJ_BIG_BUILDING,
	OBJ_GROUND_PLANE,
	OBJ_EXPLOSION,
	OBJ_SHIELD,
    OBJ_RING,
    OBJ_ENEMY_STRIKER
} GameObjectType;

//AI -written constants code for barrel roll.

// --- constants ---
#define BARREL_ROLL_DURATION   18    // total frames for one roll
#define BARREL_ROLL_HALF       9    // midpoint (constant → decay phase)
#define BARREL_ROLL_RZ_RATE    -0.2f // rz radians/frame during constant phase
#define BARREL_ROLL_MOVE_RATE  1.5f // world units/frame during constant phase
#define BARREL_ROLL_COOLDOWN   18    // frames after roll before another allowed

// --- state (declare at top of file with other globals) ---
int barrel_roll_timer    = 0;
int barrel_roll_dir      = 0;
int barrel_roll_cooldown = 0;
// int prev_q = 0;
// int prev_e = 0;

// Rings Stuff
#define MAX_RINGS 4
#define RING_SLOT 35

// Ring behavior constants
#define RING_APPROACH_SPEED  1.5f    // how fast rings move toward the player
#define RING_SPAWN_Z         120.0f  // how far away rings spawn
#define RING_DESPAWN_Z       -5.0f   // when to deactivate (behind camera)
#define RING_WOBBLE_SPEED    0.02f   // how fast the ring wobbles (radians/frame)
#define RING_WOBBLE_AMP_X    8.0f    // max wobble in X
#define RING_WOBBLE_AMP_Y    6.0f    // max wobble in Y
#define RING_SPAWN_INTERVAL  90      // frames between ring spawns
 
// Ring flythrough detection
#define RING_PASS_HX  7.0f   // half-width of the "hole" hitbox in X
#define RING_PASS_HY  7.0f   // half-height of the "hole" hitbox in Y  
#define RING_PASS_HZ  3.0f   // depth tolerance for flythrough detection

// Sequencing Code -----------------------------------------------------------------------------

// Wave system
typedef enum {
    WAVE_SHIPS,
    WAVE_SWOOPERS,
} WaveType;

int wave_number = 1;
WaveType current_wave = WAVE_SHIPS;
int enemies_spawned = 0;
int enemies_killed = 0;
int enemies_total = 1;  // first wave has 1 enemy ship
bool wave_active = true;
int wave_cooldown_timer = 0;
int time_since_last_ship = 0;
int ship_spawn_interval = 60;
#define WAVE_COOLDOWN 300  // 6 seconds between waves

// Ring healing
#define RING_HP_BONUS 2          // health points per ring (player health is ~20)
#define RING_SPAWN_INTERVAL_MIN 120
#define RING_SPAWN_INTERVAL_MAX 300
int next_ring_interval = 150;

//Enemy Struct Stuff ---------------------------------------------------------------------------------------------
// AI Assissted design of ship 

#define ENEMY_BULLET_SPEED 2.0f
#define BULLET_LIFETIME 120

// #define BULLET_VERT_COUNT     6
// #define BULLET_TRIANGLE_COUNT 8

#define ENEMY_CHASE_SPEED    1.2f
#define ENEMY_WANDER_SPEED   1.8f
#define ENEMY_LAG_FACTOR     0.03f   // how lazily it follows the player (0=frozen, 1=instant)
#define ENEMY_ATTACK_RANGE   40.0f   // how close before it considers attacking
#define ENEMY_ATTACK_PAUSE   30      // frames to hold still while shooting
#define ENEMY_CHASE_MIN_TIME 60      // minimum frames in chase before allowing attack
#define ENEMY_WANDER_ARRIVE  3.0f    // distance threshold to "arrive" at wander target
#define ENEMY_SHOT_INTERVAL  10      // frames between each of the 3 shots

typedef enum {
    CHASE,
    ATTACK,
    WANDER
} EnemyState;

typedef struct {
    EnemyState state;
	EnemyState last_idle_state;
    int timer;
    int shots_fired;
    float wander_x;
    float wander_y; 
} Enemy;

Enemy enemy[20];

void init_enemy(int slot) {
    enemy[slot].state = CHASE;
	enemy[slot].last_idle_state = CHASE;
    enemy[slot].timer = 0;
    enemy[slot].shots_fired = 0;
    enemy[slot].wander_x = 0.0f;
    enemy[slot].wander_y = 0.0f;
}

void send_triangle(/* copy exact params from line 1638 */);
void ensure_clockwise(/* copy exact params from line 2322 */);
typedef struct {
    float x, y, z;
    float rx, ry, rz;
    float vx, vy, vz;

    float model_verts[48][3];
    float world_verts[48][3];
    uint8_t vertex_count;

    uint8_t triangles[48][3];
    uint8_t colors[48];
    uint8_t triangle_count;

    uint8_t  tag;
    int16_t  health;
    bool     active;
    bool update_position;
    bool extended_drawing_priviliges;

    uint8_t has_fired;
    uint16_t lifetime;
} GameObject;

GameObject objects[MAX_OBJECTS];

//---------------------------------------------------------------------------------------------------------------


//Constants (adapted using Claude):
// rotation speed for player
#define ROT         0.035f    // ~2 degrees per frame

// pitch limits
#define MAX_PITCH_UP    0.610f  // ~35 degrees
#define MAX_PITCH_DOWN  0.262f  // ~15 degrees

// yaw limit
// this implicitly controls how far it drifts across the screen
#define MAX_YAW     0.523f    // ~30 degrees

// roll / banking
#define BANK_ANGLE  0.698f    // ~40 degrees max lean
#define BANK_SPEED  0.12f     // lerp speed, 0=never reaches, 1=instant

// how fast the ship moves in world space per frame
// this will need tuning relative to your world scale
#define MOVE_SPEED  1.0f

// world space bounds — optional hard clamp if yaw limit isn't enough
#define X_BOUND     25.0f
#define Y_BOUND     25.0f

#define BARREL_ROLL_DODGE 8.0f
#define BARREL_ROLL_SPEED 0.21f

float barrel_roll_progress = 0.0f;
int   barrel_roll_active = 0;
int   barrel_roll_prev_active = 0;

int player_dead = 0;
uint32_t time_died;

//AUDIO STUFF

//this function was made with AI
void send_audio_track(uint32_t audio_start, uint32_t audio_end, uint8_t volume) {
    // addresses first — they need to be stable when valid asserts
    *lw_pio_audio_addr_start = audio_start;
    *lw_pio_audio_addr_end   = audio_end;

    // assert valid (bit 8) with the shift-amount volume
    *lw_pio_audio_vol = (1u << 8) | (volume & 0xFF);

    // give the FPGA enough time to capture and dispatch.
    // a few microseconds is plenty at 100 MHz.
    usleep(10);

    // clear valid so the next call can fire
    *lw_pio_audio_vol = 0;
}

// Explosion Stuff ---------------------------------------------------------------------------------------------
#define EXPLOSION_VERT_COUNT 6
#define EXPLOSION_TRIANGLE_COUNT 8
#define EXPLOSION_DURATION 24       // frames total
#define EXPLOSION_MAX_SCALE 7.0f 
#define EXPLOSION_SLOT 33   

#define SWOOPER_VERT_COUNT 3
#define SWOOPER_TRIANGLE_COUNT 1


static const float SWOOPER_VERTS[][3] = {
    {  0.0f,  0.0f, 0.0f },  // 0 top
    {  4.0f,  0.0f, 0.0f },  // 1 upper right
    {  2.0f, -2.0f, 0.0f },  // 2 lower right
    { -2.0f, -3.0f, 0.0f },  // 3 lower left
    { -3.0f,  1.5f, 0.0f }  // 4 upper left
};

static const uint8_t SWOOPER_TRIANGLES[][3] = {
    {0, 1, 2},
   {0, 2, 3},
   {0, 3, 4}
};

static const uint8_t SWOOPER_COLORS[] = {
    255,
    220,
    180
};

#define SHIELD_VERT_COUNT 6

static const float SHIELD_VERTS[][3] = {
{ -1,0,0 }, 
{1,0,0},
{ 2,2,0 }, 
{1,4,0},
{ -1.1f,4,0 }, 
{-2,2,0}
};

#define SHIELD_TRIANGLE_COUNT 4

static const uint8_t SHIELD_TRIANGLES[][3] = {
{0, 1, 2}, 
{0, 2, 3},
{0, 3, 4},
{0, 4, 5},
};

static const uint8_t SHIELD_COLORS[] = {
255,255,255,255
}; 


static const float EXPLOSION_VERTS[][3] = {
    { 0.0f,  1.0f,  0.0f},  
    { 0.0f, -1.0f,  0.0f},  
    { 1.0f,  0.0f,  0.0f},  
    {-1.0f,  0.0f,  0.0f},  
    { 0.0f,  0.0f,  1.0f},  
    { 0.0f,  0.0f, -1.0f},  
};

static const uint8_t EXPLOSION_TRIANGLES[][3] = {
    // top half
    {0, 2, 4},
    {0, 4, 3},
    {0, 3, 5},
    {0, 5, 2},
    // bottom half
    {1, 4, 2},
    {1, 3, 4},
    {1, 5, 3},
    {1, 2, 5},
};

// orange and red prism
static const uint8_t EXPLOSION_COLORS[] = {
    244,  
    228,  
    244,
    228,
    224,  
    244,
    224,
    244,
};

// Collision Detection params --------------------------------------------------------------------------------------------

// Player ship bounding box
#define PLAYER_BB_HX  5.0f
#define PLAYER_BB_HY  1.5f
#define PLAYER_BB_HZ  4.0f
#define PLAYER_BB_OZ  3.5f

// Enemy ship bounding box
#define ENEMY_BB_HX  5.0f
#define ENEMY_BB_HY  5.0f
#define ENEMY_BB_HZ  4.0f

#define ENEMY_HITS_TO_DIE   3
#define PLAYER_HITS_TO_DIE  20

bool game_paused = false;

int point_in_box(float px, float py, float pz,
                 float cx, float cy, float cz,
                 float hx, float hy, float hz) 
{
    return (px >= cx - hx && px <= cx + hx &&
            py >= cy - hy && py <= cy + hy &&
            pz >= cz - hz && pz <= cz + hz);
}


// Shield & Health Bars ------------------------------------------------------------
#define SHIELD_MAX_HEALTH 100
#define SHIELD_DRAIN_RATE    2   // per frame while active
#define SHIELD_RECHARGE_RATE 1     // per frame during cooldown
#define SHIELD_HIT_COST      20   // shield health lost per hit

int   shield_health   = SHIELD_MAX_HEALTH;
bool  shield_active   = false;
bool  shield_cooldown = false;

// HUD Layout
#define BAR_X   10
#define BAR_Y    8
#define BAR_W   80
#define BAR_H    3
#define BAR_GAP  10

void send_hud(int next_tag) {

    // Health Bar
    int hp_filled_w = (BAR_W * objects[0].health / PLAYER_HITS_TO_DIE);
    if (hp_filled_w < 0) {
        hp_filled_w = 0;
    }
    
    if (hp_filled_w > 0) {
        Triangle2D hp1 = {
            // AI Assisted Debug
            .v0_x = BAR_X << 6,                    .v0_y = BAR_Y << 6,
            .v1_x = (BAR_X + hp_filled_w) << 6,    .v1_y = BAR_Y << 6,
            .v2_x = (BAR_X + hp_filled_w) << 6,    .v2_y = (BAR_Y + BAR_H) << 6,
            .color = 224, .tag = next_tag++, .depth = 0
        };
        Triangle2D hp2 = {
            .v0_x = BAR_X << 6,                    .v0_y = BAR_Y << 6,
            .v1_x = (BAR_X + hp_filled_w) << 6,    .v1_y = (BAR_Y + BAR_H) << 6,
            .v2_x = BAR_X << 6,                    .v2_y = (BAR_Y + BAR_H) << 6,
            .color = 224, .tag = next_tag++, .depth = 0
        };
        ensure_clockwise(&hp1);
        ensure_clockwise(&hp2);
        send_triangle(&hp1);
        send_triangle(&hp2);
    }

    // Shield Bar
    int shield_y = BAR_Y + BAR_H + BAR_GAP;
    int sh_filled_w = (BAR_W * 1.5f * shield_health) / SHIELD_MAX_HEALTH;
    if (sh_filled_w < 0) {
        sh_filled_w = 0;
    }

    // Bar is blue when shield is available, grey during cooldown
    uint8_t shield_color = shield_cooldown ? 146 : 27;
    
    if (sh_filled_w > 0) {
        Triangle2D sh1 = {
            .v0_x = BAR_X << 6,                    .v0_y = shield_y << 6,
            .v1_x = (BAR_X + sh_filled_w) << 6,    .v1_y = shield_y << 6,
            .v2_x = (BAR_X + sh_filled_w) << 6,    .v2_y = (shield_y + BAR_H) << 6,
            .color = shield_color, .tag = next_tag++, .depth = 0
        };
        Triangle2D sh2 = {
            .v0_x = BAR_X << 6,                    .v0_y = shield_y << 6,
            .v1_x = (BAR_X + sh_filled_w) << 6,    .v1_y = (shield_y + BAR_H) << 6,
            .v2_x = BAR_X << 6,                    .v2_y = (shield_y + BAR_H) << 6,
            .color = shield_color, .tag = next_tag++, .depth = 0
        };
        ensure_clockwise(&sh1);
        ensure_clockwise(&sh2);
        send_triangle(&sh1);
        send_triangle(&sh2);
    }
}
bool active_tick;
void shield_update() {
    static int prev_input_x = 0;
    // Q toggles shield on, only if not in cooldown
    if (input_a && input_s && input_d && !prev_input_x && !shield_cooldown) {
        shield_active = 1; //!shield_active;
    }

    if(active_tick) {
        active_tick = 0;
    if (shield_active) {
        shield_health -= SHIELD_DRAIN_RATE;
        if (shield_health <= 0) {
            shield_health  = 0;
            shield_active  = false;
            shield_cooldown = true;
        }
        objects[34].active = 1;
    } 

    else {
        objects[34].active = 0;
    }

    if (shield_cooldown) {
        shield_health += SHIELD_RECHARGE_RATE;
        if (shield_health >= SHIELD_MAX_HEALTH) {
            shield_health  = SHIELD_MAX_HEALTH;
            shield_cooldown = false;
        }
    }
}

else {
    active_tick = 1;
}
}
//--------------------------------------------------------------------------------------------

//AI - made helper functions, to clamp and to
// get colors in 8-bit format
float clamp(float val, float min, float max) {
    if (val < min) return min;
    if (val > max) return max;
    return val;
}


//NEW COOLER SHIP



//player vertices
#define PLAYER_VERT_COUNT 11

static const float PLAYER_VERTS[][3] = {
	//main body
    { 0,  0,  7},   
	{ 1,  0,  1},
	{ -1,  0,  1},
	{ 0,  0,  0},
	{ 0,  1,  2},

	//right wing
	{ 2,  0,  2}, //5
	{ 5,  0,  -2}, //6
	{ 2,  1,  1}, //7

	//left wing
	{ -2,  0,  2}, //8
	{ -5,  0,  -2}, //9
	{ -2,  1,  1}, //10
};

#define PLAYER_TRIANGLE_COUNT 13

static const uint8_t PLAYER_TRIANGLES[][3] = {
	//main body
	{0, 2, 4},
    {0, 1, 4},
    {0, 1, 2},
    {1, 2, 3},
	{1, 2, 4},
	//right wing
	{2, 5, 7},
	{5, 6, 7},
	{2, 7, 6},
	{2, 5, 6},

	//left wing
	{1, 8, 10},
	{8, 9, 10},
	{1, 10, 9},
	{1, 8, 9},

};

static const uint8_t PLAYER_TRIANGLE_COLORS[] = {
	73,
	73,
	73,
	73,
	73,

	146,
	146,
	146,
	146,

	146,
	146,
	146,
	146,
};

static const uint8_t PLAYER_TRIANGLE_COLORS_ROLL[] = {
	23,
	23,
	23,
	23,
	23,

	43,
	43,
	43,
	43,

	43,
	43,
	43,
	43,
};

static const uint8_t PLAYER_TRIANGLE_COLORS_DAMAGE[] = {
	160,
	160,
	160,
	160,
	160,

	96,
	96,
	96,
	96,

	96,
	96,
	96,
	96,
};

// END OF NEW COOLER SHIP

//Enemy Ship Vertices ---------------------------------------------------------------------------------

#define ENEMY_SHIP_VERT_COUNT 21

static const float ENEMY_SHIP_VERTS[][3] = {
	{ 0.8,  0.0,  0.8},  // 0
    {-0.8,  0.0,  0.8},  // 1
    {-0.8,  0.0, -0.8},  // 2
    { 0.8,  0.0, -0.8},  // 3
    { 0.8,  2.0,  0.8},  // 4
    {-0.8,  2.0,  0.8},  // 5
    {-0.8,  2.0, -0.8},  // 6
    { 0.8,  2.0, -0.8},  // 7
    {-2.4, -0.12,  1.6}, // 8
    {-2.4,  2.12,  1.6}, // 9
    {-2.4,  2.12, -1.6}, // 10
    {-2.4, -0.12, -1.6}, // 11
    { 2.4, -0.12,  1.6}, // 12
    { 2.4,  2.12,  1.6}, // 13
    { 2.4,  2.12, -1.6}, // 14
    { 2.4, -0.12, -1.6}, // 15
    {-0.8,  0.6,  0.0},  // 16
    {-2.4,  0.6,  0.0},  // 17
    { 0.8,  0.6,  0.0},  // 18
    { 2.4,  0.6,  0.0},  // 19
    { 0.0, -0.8,  0.0},  // 20
};

#define ENEMY_SHIP_TRIANGLE_COUNT 24

static const uint8_t ENEMY_SHIP_TRIANGLES[][3] = {
    {0, 1, 2},    
    {0, 2, 3},    
    {4, 7, 6},    
    {4, 6, 5},    
    {0, 1, 5},    
    {0, 5, 4},    
    {3, 2, 6},    
    {3, 6, 7},    
    {1, 2, 6},    
    {1, 6, 5},    
    {0, 3, 7},    
    {0, 7, 4},    
    {8,  9, 10},  
    {8, 10, 11},  
    {12, 13, 14},
    {12, 14, 15}, 
    {16, 17,  9}, 
    {16, 17,  8}, 
    {18, 19, 13}, 
    {18, 19, 12}, 
    {20, 0, 1},   
    {20, 1, 2},  
    {20, 2, 3},   
    {20, 3, 0}   
};

static const uint8_t ENEMY_SHIP_COLORS[] = {
    73,  
    73,  
    72,  
    72,  
    145,  
    145,  
    109, 
    109,  
    109,  
    109,  
    109, 
    109,  
    160,  
    128,  
    160,  
    128,  
    146, 
    146,  
    146, 
    146,  
    196,  
    160,  
    196,  
    160
};


//-----------------------------------------------------------------------------------------------------

// Ground Plane

#define GROUND_PLANE_VERT_COUNT 8

static const float GROUND_PLANE_VERTS[][3] = {
	//main body
    { -20,  0,  0}, 
	{ 20,  0,  0},
	{ -20,  0,  10}, 
	{ 20,  0,  10},  
	{ -20,  0,  20}, 
	{ 20,  0,  20},
	{ -20,  0,  30}, 
	{ 20,  0,  30}, 

};

#define GROUND_PLANE_TRIANGLE_COUNT 6

static const uint8_t GROUND_PLANE_TRIANGLES[][3] = {
	{0, 1, 3},
	{0, 2, 3},

	{2, 3, 5},
	{2, 4, 5},

	{4, 5, 7},
	{4, 6, 7},


};

static const uint8_t GROUND_PLANE_TRIANGLE_COLORS[] = {
	28,
	28,
	16,
	16,
	28,
	28,
	16,
	16,
};

//big building

#define BIG_BUILDING_VERT_COUNT 8

static const float BIG_BUILDING_VERTS[][3] = {
	
    { -2,  0,  0}, 
	{ 2,  0,  0}, 
	{ -2,  0,  4}, 
	{ 2,  0,  4}, 

	{ -2,  5,  0}, 
	{ 2,  5,  0}, 
	{ -2,  5,  4}, 
	{ 2,  5,  4}, 
};

#define BIG_BUILDING_TRIANGLE_COUNT 10

static const uint8_t BIG_BUILDING_TRIANGLES[][3] = {

	//main sides
	{0, 1, 5},
	{0, 4, 5},

	{1, 3, 7},
	{1, 3, 5},

	{2, 3, 7},
	{2, 6, 7},

	{0, 2, 4},
	{0, 2, 6},

	//top
	{4, 5, 6},
	{5, 6, 7},


};

static const uint8_t BIG_BUILDING_TRIANGLE_COLORS[] = {
	123,
	123,

	123,
	123,

	123,
	123,

	123,
	123,

	123,
	123,

	123,
	123,

};

//player vertices
#define PLAYER_BULLET_VERT_COUNT 12

static const float PLAYER_BULLET_VERTS[][3] = {
	//left
    { -2,  0,  4},   //0
	{ -3,  0,  3},   //1
	{ -1,  0,  3},   //2
	{ -2,  0,  0},   //3
	{ -2,  1,  3}, //4
	{ -2,  -1,  3}, //5

	//right

	{ 2,  0,  4},   //6
	{ 3,  0,  3},   //7
	{ 1,  0,  3},   //8
	{ 2,  0,  0},   //9
	{ 2,  1,  3},  //10
	{ 2,  -1,  3}, //11
};

#define PLAYER_BULLET_TRIANGLE_COUNT 16

static const uint8_t PLAYER_BULLET_TRIANGLES[][3] = {
	//main body
	{0, 1, 4},
	{1, 3, 4},
	{2, 3, 4},
	{0, 2, 4},

	{0, 1, 5},
	{1, 3, 5},
	{2, 3, 5},
	{0, 2, 5},

	{6, 7, 10},
	{7, 9, 10},
	{8, 9, 10},
	{6, 8, 10},

	{6, 7, 11},
	{7, 9, 11},
	{8, 9, 11},
	{6, 8, 11},
};

static const uint8_t PLAYER_BULLET_TRIANGLE_COLORS[] = {
	91,
	91,
	91,
	91,

	91,
	91,
	91,
	91,

	91,
	91,
	91,
	91,

	91,
	91,
	91,
	91,

};

//ENEMY BULLET

#define ENEMY_BULLET_VERT_COUNT 6

static const float ENEMY_BULLET_VERTS[][3] = {
    { 0.0f,  0.0f,  1.5f},   // 0  nose tip       — points in +Z
    { 0.0f,  0.0f, -1.0f},   // 1  tail tip
    { 0.3f,  0.0f,  0.0f},   // 2  right midpoint
    {-0.3f,  0.0f,  0.0f},   // 3  left midpoint
    { 0.0f,  0.3f,  0.0f},   // 4  top midpoint
    { 0.0f, -0.3f,  0.0f},   // 5  bottom midpoint
};

// 8 triangles forming a pointed diamond tube

#define ENEMY_BULLET_TRIANGLE_COUNT 8

static const uint8_t ENEMY_BULLET_TRIANGLES[][3] = {
    // nose cone (4 faces from tip to midpoints)
    {0, 2, 4},
    {0, 4, 3},
    {0, 3, 5},
    {0, 5, 2},
    // tail cone (4 faces from midpoints to tail)
    {1, 4, 2},
    {1, 3, 4},
    {1, 5, 3},
    {1, 2, 5}
};

static const uint8_t ENEMY_BULLET_COLORS[] = {
    224,  
    192,  
    224,  
    192,  
    160,  
    192,  
    160,  
    192
};

// AI Assisted 
#define RING_VERT_COUNT 24
 
static const float RING_VERTS[][3] = {
    // Side 0 (angle=0°, center at X=10, Y=0)
    { 10.00f,  2.50f,  0.00f },  // 0: top
    { 12.50f,  0.00f,  0.00f },  // 1: outer
    { 10.00f, -2.50f,  0.00f },  // 2: bottom
    {  7.50f,  0.00f,  0.00f },  // 3: inner
 
    // Side 1 (angle=60°, center at X=5, Y=8.66)
    {  5.00f, 11.16f,  0.00f },  // 4: top
    {  6.25f,  8.66f,  2.17f },  // 5: outer
    {  5.00f,  6.16f,  0.00f },  // 6: bottom
    {  3.75f,  8.66f, -2.17f },  // 7: inner
 
    // Side 2 (angle=120°, center at X=-5, Y=8.66)
    { -5.00f, 11.16f,  0.00f },  // 8: top
    { -3.75f,  8.66f,  2.17f },  // 9: outer
    { -5.00f,  6.16f,  0.00f },  // 10: bottom
    { -6.25f,  8.66f, -2.17f },  // 11: inner
 
    // Side 3 (angle=180°, center at X=-10, Y=0)
    { -10.00f,  2.50f,  0.00f },  // 12: top
    { -12.50f,  0.00f,  0.00f },  // 13: outer
    { -10.00f, -2.50f,  0.00f },  // 14: bottom
    {  -7.50f,  0.00f,  0.00f },  // 15: inner
 
    // Side 4 (angle=240°, center at X=-5, Y=-8.66)
    { -5.00f, -6.16f,  0.00f },  // 16: top
    { -6.25f, -8.66f, -2.17f },  // 17: outer  
    { -5.00f,-11.16f,  0.00f },  // 18: bottom
    { -3.75f, -8.66f,  2.17f },  // 19: inner
 
    // Side 5 (angle=300°, center at X=5, Y=-8.66)
    {  5.00f, -6.16f,  0.00f },  // 20: top
    {  6.25f, -8.66f, -2.17f },  // 21: outer
    {  5.00f,-11.16f,  0.00f },  // 22: bottom
    {  3.75f, -8.66f,  2.17f },  // 23: inner
};
 
#define RING_TRIANGLE_COUNT 48
 
static const uint8_t RING_TRIANGLES[][3] = {
    // Side 0 -> Side 1 (4 quads, 8 triangles)
    {0, 4, 5},   {0, 5, 1},    // top-outer
    {1, 5, 6},   {1, 6, 2},    // outer-bottom
    {2, 6, 7},   {2, 7, 3},    // bottom-inner
    {3, 7, 4},   {3, 4, 0},    // inner-top
 
    // Side 1 -> Side 2
    {4, 8, 9},   {4, 9, 5},
    {5, 9, 10},  {5, 10, 6},
    {6, 10, 11}, {6, 11, 7},
    {7, 11, 8},  {7, 8, 4},
 
    // Side 2 -> Side 3
    {8, 12, 13},  {8, 13, 9},
    {9, 13, 14},  {9, 14, 10},
    {10, 14, 15}, {10, 15, 11},
    {11, 15, 12}, {11, 12, 8},
 
    // Side 3 -> Side 4
    {12, 16, 17}, {12, 17, 13},
    {13, 17, 18}, {13, 18, 14},
    {14, 18, 19}, {14, 19, 15},
    {15, 19, 16}, {15, 16, 12},
 
    // Side 4 -> Side 5
    {16, 20, 21}, {16, 21, 17},
    {17, 21, 22}, {17, 22, 18},
    {18, 22, 23}, {18, 23, 19},
    {19, 23, 20}, {19, 20, 16},
 
    // Side 5 -> Side 0 (close the ring)
    {20, 0, 1},   {20, 1, 21},
    {21, 1, 2},   {21, 2, 22},
    {22, 2, 3},   {22, 3, 23},
    {23, 3, 0},   {23, 0, 20},
};
 
// Silver color scheme (8-bit color value ~219 = light gray/silver)
// Light blue variant uses ~187
static const uint8_t RING_COLORS_SILVER[] = {
    // Each pair of triangles forms one quad face
    // Alternating shades for visual depth
    219, 219, 183, 183, 219, 219, 183, 183,  // side 0->1
    219, 219, 183, 183, 219, 219, 183, 183,  // side 1->2
    219, 219, 183, 183, 219, 219, 183, 183,  // side 2->3
    219, 219, 183, 183, 219, 219, 183, 183,  // side 3->4
    219, 219, 183, 183, 219, 219, 183, 183,  // side 4->5
    219, 219, 183, 183, 219, 219, 183, 183,  // side 5->0
};
 
// Light blue color scheme
static const uint8_t RING_COLORS_BLUE[] = {
    91, 91, 55, 55, 91, 91, 55, 55,
    91, 91, 55, 55, 91, 91, 55, 55,
    91, 91, 55, 55, 91, 91, 55, 55,
    91, 91, 55, 55, 91, 91, 55, 55,
    91, 91, 55, 55, 91, 91, 55, 55,
    91, 91, 55, 55, 91, 91, 55, 55,
};


GameObject objects[MAX_OBJECTS];

//triangle buffers
#define MAX_TRIANGLES 256
Triangle2D triangle_buffer[2][MAX_TRIANGLES];
int        triangle_counts[2];
int        write_buf = 0;   // where to write each frame
int        read_buf  = 1;   // where to read each frame
//they should flip each frame


typedef struct {
	float x, y, z;
    float rx, ry, rz; //rotation
	float FOV;

} Camera;

Camera cam = {
    .x   = 0.0f,
    .y   = 0.0f,
    .z   = -15.0f,
    .rx  = 0.0f,
    .ry  = 0.0f,
    .rz  = 0.0f,
    .FOV = 120.0f
};

//ENEMY SHIP STUFF -------------------------------------------------------------------------


float rand_range(float low, float high) {
    return low + ((float)rand() / (float)RAND_MAX) * (high - low); 
}

int enemy_bullet_pointer = 17;


void spawn_enemy_bullet(float origin_x, float origin_y, float origin_z, float dx, float dy, float dz) {
    objects[enemy_bullet_pointer].x  = origin_x;
    objects[enemy_bullet_pointer].y  = origin_y;
    objects[enemy_bullet_pointer].z  = origin_z;
    objects[enemy_bullet_pointer].vx = dx * ENEMY_BULLET_SPEED;
    objects[enemy_bullet_pointer].vy = dy * ENEMY_BULLET_SPEED;
    objects[enemy_bullet_pointer].vz = dz * ENEMY_BULLET_SPEED;
    objects[enemy_bullet_pointer].active = 1;
    objects[enemy_bullet_pointer].update_position = 1;
    objects[enemy_bullet_pointer].health = BULLET_LIFETIME;

    // orient the laser segment to face its travel direction
    objects[enemy_bullet_pointer].ry = atan2f(dx, dz);
	objects[enemy_bullet_pointer].rx = -asinf(dy);
	objects[enemy_bullet_pointer].rz = 0.0f;

	//increment pointer
	if(enemy_bullet_pointer == 24) {
		enemy_bullet_pointer = 17;
	}
	else {
		enemy_bullet_pointer = enemy_bullet_pointer + 1;
	}
}



void enemy_ship_update(GameObject* obj, int slot) {
    Enemy* e = &enemy[slot];
    GameObject* player = &objects[0];

	float len;
	float dx = player->x - obj->x;
	float dy = player->y - obj->y;
	float dz = player->z - obj->z;
	float dist = sqrtf(dx*dx + dy*dy + dz*dz);  // now full 3D

	obj->ry = atan2f(dx, dz);               // yaw toward player in XZ plane
	obj->rx = -asinf(dy / (dist + 0.01f));  // pitch up/down toward player
	obj->update_position = 1;

	float nx;
	float ny;
	float nz;

    e->timer++;
    switch(e->state) {
        case CHASE:
			e->last_idle_state = CHASE;

            obj->x += dx * ENEMY_LAG_FACTOR;
            obj->y += dy * ENEMY_LAG_FACTOR;

            if(dist < ENEMY_ATTACK_RANGE && e->timer > ENEMY_CHASE_MIN_TIME) {
                e->state = ATTACK;
                e->timer = 0;
                e->shots_fired = 0;
            }
            else if (e->timer > ENEMY_CHASE_MIN_TIME * 2.5) {
                e->state = WANDER;
                e->timer = 0;
                e->wander_x = rand_range(-X_BOUND * 0.8F, X_BOUND * 0.8f);
                e->wander_y = rand_range(-Y_BOUND * 0.8F, Y_BOUND * 0.8f);
            }
            obj->update_position = 1;
            break;

        case ATTACK: {
            if (e->shots_fired < 3 && e->timer % ENEMY_SHOT_INTERVAL == 0 && e->timer > 0) {
                len = dist > 0.01f ? dist : 0.01f;
				nx = dx / len;
				ny = dy / len;
				nz = dz / len;

                spawn_enemy_bullet(obj->x, obj->y, obj->z, nx, ny, nz);
                e->shots_fired++;
            }
            // after firing three times the ship heads somewhere random
            if (e->timer >= ENEMY_ATTACK_PAUSE) {
				if(e->last_idle_state == CHASE) {
					e->state = WANDER;
				}
                else {
					e->state = CHASE;
				}
                e->timer = 0;
                e->wander_x = rand_range(-X_BOUND * 0.8f, X_BOUND * 0.8f);
                e->wander_y = rand_range(-Y_BOUND * 0.8f, Y_BOUND * 0.8f);
            }
            break;
		}
        case WANDER: {
			e->last_idle_state = WANDER;

            float wx = e->wander_x - obj->x;
            float wy = e->wander_y - obj->y;
            float wdist = sqrtf(wx*wx + wy*wy);
            
            if (wdist > ENEMY_WANDER_ARRIVE) {
                obj->x += wx * (ENEMY_WANDER_SPEED/wdist);
                obj->y += wy * (ENEMY_WANDER_SPEED/wdist);
            }
            else {
                e->state = ATTACK;
                e->timer = 0;
            }
			
            obj->update_position = 1;
            break; 
		}

    }


}


//------------------------------------------------------------------------------------------

//AI-ASSISTED
void init_from_tag(GameObject* obj, GameObjectType tag) {
	//get memory allocaated
    memset(obj, 0, sizeof(GameObject));
    obj->tag    = tag;
    obj->active = 0;

    switch (tag) {
        case OBJ_PLAYER:
            obj->health         = 20;
            obj->vertex_count   = PLAYER_VERT_COUNT;
            obj->triangle_count = PLAYER_TRIANGLE_COUNT;
            memcpy(obj->model_verts, PLAYER_VERTS,  sizeof(PLAYER_VERTS));
            memcpy(obj->triangles,   PLAYER_TRIANGLES,   sizeof(PLAYER_TRIANGLES));
            memcpy(obj->colors,      PLAYER_TRIANGLE_COLORS, sizeof(PLAYER_TRIANGLE_COLORS));

            break;

		case OBJ_BULLET_PLAYER:
            obj->health         = 1;
            obj->vertex_count   = PLAYER_BULLET_VERT_COUNT;
            obj->triangle_count = PLAYER_BULLET_TRIANGLE_COUNT;
            memcpy(obj->model_verts, PLAYER_BULLET_VERTS,  sizeof(PLAYER_BULLET_VERTS));
            memcpy(obj->triangles,   PLAYER_BULLET_TRIANGLES,   sizeof(PLAYER_BULLET_TRIANGLES));
            memcpy(obj->colors,      PLAYER_BULLET_TRIANGLE_COLORS, sizeof(PLAYER_BULLET_TRIANGLE_COLORS));
            break;

		case OBJ_BULLET_ENEMY:
            obj->health         = 1;
            obj->vertex_count   = ENEMY_BULLET_VERT_COUNT;
            obj->triangle_count = ENEMY_BULLET_TRIANGLE_COUNT;
            memcpy(obj->model_verts, ENEMY_BULLET_VERTS,     sizeof(ENEMY_BULLET_VERTS));
            memcpy(obj->triangles,   ENEMY_BULLET_TRIANGLES,  sizeof(ENEMY_BULLET_TRIANGLES));
            memcpy(obj->colors,      ENEMY_BULLET_COLORS,     sizeof(ENEMY_BULLET_COLORS));
            break;

		case OBJ_GROUND_PLANE:
			obj->health         = 1;
			obj->vertex_count   = GROUND_PLANE_VERT_COUNT;
            obj->triangle_count = GROUND_PLANE_TRIANGLE_COUNT;
            memcpy(obj->model_verts, GROUND_PLANE_VERTS,  sizeof(GROUND_PLANE_VERTS));
            memcpy(obj->triangles,   GROUND_PLANE_TRIANGLES,   sizeof(GROUND_PLANE_TRIANGLES));
            memcpy(obj->colors,      GROUND_PLANE_TRIANGLE_COLORS, sizeof(GROUND_PLANE_TRIANGLE_COLORS));
			break;

		case OBJ_ENEMY_SHIP:
			obj->health         = 10;
			obj->vertex_count   = ENEMY_SHIP_VERT_COUNT;
			obj->triangle_count = ENEMY_SHIP_TRIANGLE_COUNT;
			memcpy(obj->model_verts, ENEMY_SHIP_VERTS,           sizeof(ENEMY_SHIP_VERTS));
            memcpy(obj->triangles,   ENEMY_SHIP_TRIANGLES,       sizeof(ENEMY_SHIP_TRIANGLES));
            memcpy(obj->colors,      ENEMY_SHIP_COLORS,          sizeof(ENEMY_SHIP_COLORS));
            break;

		case OBJ_EXPLOSION: 
        {
            obj->health         = EXPLOSION_DURATION;
            obj->vertex_count   = EXPLOSION_VERT_COUNT;
            obj->triangle_count = EXPLOSION_TRIANGLE_COUNT;
            memcpy(obj->model_verts, EXPLOSION_VERTS,     sizeof(EXPLOSION_VERTS));
            memcpy(obj->triangles,   EXPLOSION_TRIANGLES,  sizeof(EXPLOSION_TRIANGLES));
            memcpy(obj->colors,      EXPLOSION_COLORS,     sizeof(EXPLOSION_COLORS));
            break;
        }
		case OBJ_SHIELD:
        {
            obj->health         = 10; // or duration-based later
            obj->vertex_count   = SHIELD_VERT_COUNT;
            obj->triangle_count = SHIELD_TRIANGLE_COUNT;
			// make it larger than player
    		
            memcpy(obj->model_verts, SHIELD_VERTS, sizeof(SHIELD_VERTS));
			
            memcpy(obj->triangles,   SHIELD_TRIANGLES, sizeof(SHIELD_TRIANGLES));
            memcpy(obj->colors,      SHIELD_COLORS, sizeof(SHIELD_COLORS));
            break;
    	}

        case OBJ_RING:
        {
            obj->health         = 1;
            obj->vertex_count   = RING_VERT_COUNT;
            obj->triangle_count = RING_TRIANGLE_COUNT;
            memcpy(obj->model_verts, RING_VERTS, sizeof(RING_VERTS));
            memcpy(obj->triangles,   RING_TRIANGLES, sizeof(RING_TRIANGLES));
            if (rand() % 2 == 0) {
                memcpy(obj->colors, RING_COLORS_SILVER, sizeof(RING_COLORS_SILVER));
            } else {
                memcpy(obj->colors, RING_COLORS_BLUE, sizeof(RING_COLORS_BLUE));
            }
            break;
        }
        case OBJ_ENEMY_SWOOPER:
            obj->health = 1;  // insta-kill
            obj->vertex_count = SWOOPER_VERT_COUNT;
            obj->triangle_count = SWOOPER_TRIANGLE_COUNT;
            memcpy(obj->model_verts, SWOOPER_VERTS, sizeof(SWOOPER_VERTS));
            memcpy(obj->triangles, SWOOPER_TRIANGLES, sizeof(SWOOPER_TRIANGLES));
            memcpy(obj->colors, SWOOPER_COLORS, sizeof(SWOOPER_COLORS));
            break;


    }
}


void spawn_swooper(GameObject* obj, float x, float y) {



        obj->x = x;
        obj->y = y;
        obj->z = 30.0f;


        //obj->vz = -1.0f;  // fast approach


        obj->active = 1;
        obj->has_fired = 0;
        obj->lifetime = 120;

}

void spawn_shield() {

    GameObject* shield = &objects[34]; // pick a free slot
	init_from_tag(shield, OBJ_SHIELD);


    shield->active = 1;
	shield->update_position = 1;
}


void spawn_explosion(float x, float y, float z) {
    init_from_tag(&objects[EXPLOSION_SLOT], OBJ_EXPLOSION);
    objects[EXPLOSION_SLOT].x = x;
    objects[EXPLOSION_SLOT].y = y;
    objects[EXPLOSION_SLOT].z = z;
    objects[EXPLOSION_SLOT].active = 1;
    objects[EXPLOSION_SLOT].update_position = 1;
}

int ring_spawn_timer = 0;
uint8_t ring_slot_pointer = RING_SLOT;

void spawn_ring() {
    init_from_tag(&objects[ring_slot_pointer], OBJ_RING);
    // spawn points
    objects[ring_slot_pointer].x = rand_range(-X_BOUND * 0.5f, X_BOUND * 0.5f);
    objects[ring_slot_pointer].y = rand_range(-Y_BOUND * 0.3f, Y_BOUND * 0.3f);
    objects[ring_slot_pointer].z = RING_SPAWN_Z;

    // velocities
    objects[ring_slot_pointer].vx = rand_range(-0.3f, 0.3f);
    objects[ring_slot_pointer].vy = rand_range(-0.2f, 0.2f);
    objects[ring_slot_pointer].vz = -RING_APPROACH_SPEED;

    objects[ring_slot_pointer].active = 1;
    objects[ring_slot_pointer].update_position = 1;
    objects[ring_slot_pointer].extended_drawing_priviliges = 1;

    ring_slot_pointer++;
    if (ring_slot_pointer >= RING_SLOT + MAX_RINGS) {
        ring_slot_pointer = RING_SLOT; 
    }

}

//change size function created with AI, to adjust game object sizes easily
void scale_model(GameObject* obj, float scale) {
    int i;
    for (i = 0; i < obj->vertex_count; i++) {
        obj->model_verts[i][0] *= scale;
        obj->model_verts[i][1] *= scale;
        obj->model_verts[i][2] *= scale;
    }
}


void initialize() {
 	int i;
    init_from_tag(&objects[0], OBJ_PLAYER);
    objects[0].active = true;

    for (i = 40; i < 49; i++) {
        init_enemy(i);
        init_from_tag(&objects[i], OBJ_ENEMY_SHIP);
        scale_model(&objects[i], 2.0f);
    }

    // swoopers
    for (i = 5; i <= 8; i++) {
        init_from_tag(&objects[i], OBJ_ENEMY_SWOOPER);
    }

    // bullets
    for (i = 0; i < 8; i++) {
        init_from_tag(&objects[i+9], OBJ_BULLET_PLAYER);
        scale_model(&objects[i+9], 2.0f);
    }
    for (i = 0; i < 8; i++) {
        init_from_tag(&objects[i+17], OBJ_BULLET_ENEMY);
        scale_model(&objects[i+17], 4.0f);
    }

    // rings (inactive, spawned by scheduler)
    for (i = 0; i < MAX_RINGS; i++) {
        init_from_tag(&objects[RING_SLOT + i], OBJ_RING);
    }

    // shield
    spawn_shield();
    scale_model(&objects[34], 1.5f);
    srand(time(NULL));

    //audio
    uint32_t audio_start = 0x08000;
    uint32_t audio_end = 0x11FBEB2;
    send_audio_track(audio_start, audio_end, 1);
}

uint8_t col;
uint8_t tag;

int16_t offset_x;
int16_t offset_y;

void send_triangle(Triangle2D* tri) {
	//AI-GEN: for packing correctly
    *lw_pio_v0 = ((uint32_t)(uint16_t)tri->v0_x << 16) | (uint16_t)tri->v0_y;
    *lw_pio_v1 = ((uint32_t)(uint16_t)tri->v1_x << 16) | (uint16_t)tri->v1_y;
    *lw_pio_v2 = ((uint32_t)(uint16_t)tri->v2_x << 16) | (uint16_t)tri->v2_y;
    *lw_pio_triangle_data = ((uint32_t)(uint8_t)tri->tag   << 24) |
                            ((uint32_t)(uint8_t)tri->color << 16);
	//end of AI-GEN: for packing correctly
}

void old_frame_update() {
	//tag = 0;
	//if there are inputs, we want to shift the triangle and draw to the screen
	//also want to draw clearing triangles at beginning
	// send_triangle(0, 0, 1, 1, 0, 2, 0, tag);
	col = col + 1;
	tag = tag + 1;

	//CW rotation
	// send_triangle(0, 0, 319 << 6, 0, 319 << 6, 240 << 6, 0, tag);
	tag = tag + 1;
    // send_triangle(0, 0, 319 << 6, 240 << 6, 0, 240 << 6, 0, tag);
	tag = tag + 1;


	if((*lw_pio_ps2 >> 1) & 1) {
		//key w presseddd
		offset_y = offset_y - 1;
	}

	if((*lw_pio_ps2 >> 4) & 1) {
		//key s pressed
		offset_y = offset_y + 1;
	}

	if((*lw_pio_ps2 >> 3) & 1) {
		//key a pressed
		offset_x = offset_x - 1;
	}

	if((*lw_pio_ps2 >> 5) & 1) {
		//key d pressed
		offset_x = offset_x + 1;
	}

	// send_triangle((100 + offset_x) << 6, (50 + offset_y) << 6, (200 + offset_x) << 6, (55 + offset_y) << 6, (150 + offset_x) << 6, (150 + offset_y) << 6, col, tag);
	


	printf("Offset x: %d\n", offset_x);
	printf("Offset y: %d\n", offset_y);
}

void game_state_update() {
    shield_update();
}

int time_when_last_fired = 0;
int time_since_last_swooper = 0;
int next_swooper = 5;
int wave_enemy_max = 1;

int time_since_last_ground_plane_initialized = 0;
#define FIRE_PERIOD 8
#define GROUND_PLANE_PERIOD 15
#define BULLET_SPEED 5.0f
#define GROUND_PLANE_Z 100

float fwd_x, fwd_y, fwd_z;
	
void level_scheduler_update() {

    if (!wave_active) {
        wave_cooldown_timer--;
        if (wave_cooldown_timer <= 0) {
            wave_active = true;
            enemies_spawned = 0;
            enemies_killed = 0;

            // alternate wave types between ships and swoopers, increasing in intensity

            current_wave = WAVE_SHIPS;

            wave_number++;

        }
    }

    if (wave_active) {
        if (current_wave == WAVE_SHIPS) {
            // spawn ships that haven't been spawned yet (slots 1-4)
            if ( (frame_counter - time_since_last_ship) > ship_spawn_interval)  { //enemies_spawned < enemies_total &&
                int i;
                for (i = 40; i < 40 + wave_enemy_max; i++) {
                    // spawn enemies randomly
                    //init_enemy(i);
                    //init_from_tag(&objects[slot], OBJ_ENEMY_SHIP);
                    objects[i].z = 30.0f + rand_range(0, 10);
                    objects[i].x = rand_range(-X_BOUND * 1.0f, X_BOUND * 1.0f);
                    objects[i].y = rand_range(-Y_BOUND * 1.0f, Y_BOUND * 1.0f);
                    objects[i].active = 1;
                    objects[i].update_position = 1;
                }

                enemies_spawned++;

                time_since_last_ship = frame_counter;
                ship_spawn_interval = 600 + (rand() & 120);

                    if(wave_enemy_max < 8) {
                        wave_enemy_max = wave_enemy_max + 1;
                    }
            
            }

            
        }
    }
	//GROUND PLANE AND BUILDINGS
	//SHOULD WORK BASED ON FRAME COUNTER OR DISTANCE

    //handle periodic spawning of swoopers
    if((frame_counter - time_since_last_swooper) > 60) {

        if(next_swooper == 8 ) {
            next_swooper = 5;
        }
        else    next_swooper += 1;
    
    time_since_last_swooper = frame_counter;
    
    // Range size: 23 - (-23) + 1 = 47
    // rand() % 47 produces 0 to 46
    // Subtract 23 to shift range to -23 to 23
    float x = (float)((rand() % 47) - 23);
    float y = (float)((rand() % 47) - 23);
    
    spawn_swooper(&objects[next_swooper], x, y);
    }

	if((frame_counter - time_since_last_ground_plane_initialized) > GROUND_PLANE_PERIOD) {
	
		time_since_last_ground_plane_initialized = frame_counter;


		//activate new ground plane object and set at distance

		objects[ground_plane_pointer].active = 1; //activate ground plane object

		//objects[ground_plane_pointer].x = 0;
		//objects[ground_plane_pointer].y = 0;
		objects[ground_plane_pointer].z = GROUND_PLANE_Z;


		if(ground_plane_pointer == 32) ground_plane_pointer = 29;
		else {
			ground_plane_pointer = ground_plane_pointer + 1;
		}
	}

	//FIRE BULLET
	if(input_space && ((frame_counter - time_when_last_fired) > FIRE_PERIOD)) {
		//fire new bullet. So activate the next bullet, increment the bullet pointer,
		// and spawn a bullet on the player's postion and rotation, and give the bullets
		//velocity equal to the player's rotation
		//activate
		objects[player_bullet_pointer].active = 1;

		//set position and rotation
		objects[player_bullet_pointer].x = objects[0].x;
		objects[player_bullet_pointer].y = objects[0].y;
		objects[player_bullet_pointer].z = 5;

		//AI Assisted: get speeds based on ship rotation
		fwd_x = sin(objects[0].ry);
		fwd_y = -sin(objects[0].rx) * cos(objects[0].ry);
		fwd_z = cos(objects[0].rx) * cos(objects[0].ry);

		objects[player_bullet_pointer].vx = fwd_x * BULLET_SPEED;
		objects[player_bullet_pointer].vy = fwd_y * BULLET_SPEED;
		objects[player_bullet_pointer].vz = fwd_z * BULLET_SPEED;

		objects[player_bullet_pointer].rx = objects[0].rx;
		objects[player_bullet_pointer].ry = objects[0].ry;
		objects[player_bullet_pointer].rz = objects[0].rz;

		//use health as lifetime, will die after 2 seconds
		objects[player_bullet_pointer].health = 45;

		time_when_last_fired = frame_counter;
		if(player_bullet_pointer == 16) player_bullet_pointer = 9;
		else {
			player_bullet_pointer = player_bullet_pointer + 1;
		}
	}

    ring_spawn_timer++;
    if (ring_spawn_timer >= RING_SPAWN_INTERVAL) {
        ring_spawn_timer = 0;
        next_ring_interval = RING_SPAWN_INTERVAL_MIN + (rand() % (RING_SPAWN_INTERVAL_MAX - RING_SPAWN_INTERVAL_MIN));
        spawn_ring();
    }

}

#define ACCEL 0.1f
#define GROUND_PLANE_SPEED 1.0f

void object_update() {
	//if active, apply functions based on case
	int i;
	for (i = 0; i < MAX_OBJECTS; i++) {
        GameObject* obj = &objects[i];
        if (!obj->active) continue; //avoid any inactive 

		switch (obj->tag) {
			case OBJ_PLAYER: {

				// target velocity from input
				float target_vx = 0.0f;
				float target_vy = 0.0f;

				//memcopy if necessary
				if(barrel_roll_active && !barrel_roll_prev_active) {
					barrel_roll_prev_active = 1;
					memcpy(obj->colors,      PLAYER_TRIANGLE_COLORS_ROLL, sizeof(PLAYER_TRIANGLE_COLORS_ROLL));
				}
				else if(!barrel_roll_active && barrel_roll_prev_active) {
					barrel_roll_prev_active = 0;
					memcpy(obj->colors,      PLAYER_TRIANGLE_COLORS, sizeof(PLAYER_TRIANGLE_COLORS));
				}

				if (!barrel_roll_active) {
					if (input_a) target_vx = -MOVE_SPEED;
					if (input_d) target_vx =  MOVE_SPEED;
					if (input_w) target_vy =  MOVE_SPEED;
					if (input_s) target_vy = -MOVE_SPEED;

					
				}

				// tick cooldown
				if (barrel_roll_cooldown > 0) barrel_roll_cooldown--;

				// edge-detect trigger — only on fresh keypress, not held
				if (!barrel_roll_active && barrel_roll_cooldown == 0) {
					if (input_q && !prev_q) {
						barrel_roll_active = 1;
						barrel_roll_dir    = -1;
						barrel_roll_timer  = 0;
					}
					else if (input_e && !prev_e) {
						barrel_roll_active = 1;
						barrel_roll_dir    = 1;
						barrel_roll_timer  = 0;
					}
				}
				prev_q = input_q;
				prev_e = input_e;

				if (barrel_roll_active) {
					barrel_roll_timer++;

					// speed factor: 1.0 for first half, then cosine decay to 0
					float speed_factor;
					if (barrel_roll_timer <= BARREL_ROLL_HALF) {
						speed_factor = 1.0f;
					} else {
						// t goes 0→1 over the second half
						float t = (float)(barrel_roll_timer - BARREL_ROLL_HALF)
								/ (float)(BARREL_ROLL_DURATION - BARREL_ROLL_HALF);
						// cosine gives smooth ease-out: 1 at t=0, 0 at t=1
						speed_factor = cosf(t * 1.5707f);  // cos(0 to π/2)
					}

					// apply rotation and movement with the same speed curve
					obj->rz += barrel_roll_dir * BARREL_ROLL_RZ_RATE * speed_factor;
					obj->x  += barrel_roll_dir * BARREL_ROLL_MOVE_RATE * speed_factor;
					obj->x   = clamp(obj->x, -X_BOUND, X_BOUND);

					// done
					if (barrel_roll_timer >= BARREL_ROLL_DURATION) {
						barrel_roll_active   = 0;
						barrel_roll_timer    = 0;
						barrel_roll_cooldown = BARREL_ROLL_COOLDOWN;
						obj->rz = 0.0f;  // snap clean to avoid float drift
					}

					obj->update_position = 1;
				}
				else {
					// not rolling — normal banking, rz decays toward 0
					obj->rz *= 0.85f;
				}

				// block all other input during roll
				if (!barrel_roll_active) {
					// ... your existing WASD velocity/banking code goes here
				}

				// lerp velocity toward target
				obj->vx += (target_vx - obj->vx) * ACCEL;
				obj->vy += (target_vy - obj->vy) * ACCEL;

				// apply to position
				obj->x += obj->vx;
				obj->y += obj->vy;

				obj->x = clamp(obj->x, -X_BOUND, X_BOUND);
				obj->y = clamp(obj->y, -Y_BOUND, Y_BOUND);

				// cosmetic rotation — only applied if not in debug mode

				float target_rx = -obj->vy / MOVE_SPEED * BANK_ANGLE;
				float target_ry =  obj->vx / MOVE_SPEED * BANK_ANGLE;
				float target_rz = -obj->vx / MOVE_SPEED * BANK_ANGLE;

				if (!input_q && !input_e) obj->rx += (target_rx - obj->rx) * BANK_SPEED;
				obj->ry += (target_ry - obj->ry) * BANK_SPEED;
				//if (!input_space) obj->rz += (target_rz - obj->rz) * BANK_SPEED;

				obj->update_position = 1;
				break;
			}

			case OBJ_GROUND_PLANE: {
				if(obj->z < (cam.z - 0.0f)) obj->active = 0;

				//update position

				obj->z += obj->vz;
				obj->update_position = 1;
				break;
			}

			case OBJ_ENEMY_SHIP: {
						
				int slot = (int)(i - 40); // 40-49
				enemy_ship_update(obj, slot);
				break;
			}

			case OBJ_BULLET_ENEMY: {
				obj->x += obj->vx;
				obj->y += obj->vy;
				obj->z += obj->vz;

				obj->health--;
				if (obj->health <= 0  ||  obj->x < -X_BOUND * 1.5f || obj->x > X_BOUND * 1.5f || obj->y < -Y_BOUND * 1.5f || obj->y > Y_BOUND * 1.5f) 
				{
					obj->active = 0; 
				}
				obj->update_position = 1;
				break;
			}


			case OBJ_BULLET_PLAYER:
			{
				//update position based on velocity
				obj->x += obj->vx;
				obj->y += obj->vy;
				obj->z += obj->vz;

				//subtract health
				obj->health -= 1;

				//check if health = 0
				if(obj->health == 0) obj->active = 0 ;
				obj->update_position = 1;
				break;
			}	
			case OBJ_EXPLOSION:
            {
                obj->health--;
                if (obj->health <= 0) {
                    obj->active = 0;
                    break;
                }
                float t = 1.0f - (float)obj->health / EXPLOSION_DURATION;
                float scale = EXPLOSION_MAX_SCALE * t;
                int v;
                for (v = 0; v < obj->vertex_count; v++) {
                    obj->model_verts[v][0] = EXPLOSION_VERTS[v][0] * scale;
                    obj->model_verts[v][1] = EXPLOSION_VERTS[v][1] * scale;
                    obj->model_verts[v][2] = EXPLOSION_VERTS[v][2] * scale;
                }
                obj->update_position = 1;
                break;
            }

			case OBJ_SHIELD: {
				GameObject* player = &objects[0];

				obj->x = player->x;
				obj->y = player->y - 2.0f;
				//obj->z = player->z;
				obj->z = player->z + 5.0f; 


				// optional: slow rotation for visual effect
				//obj->ry += 0.02f;


				obj->update_position = 1;
				break;
			}

            case OBJ_RING:
            {
                obj->x += obj->vx;
                obj->y += obj->vy;
                obj->z += obj->vz;

                // Despawn after leaving cam frame
                if (obj->z < RING_DESPAWN_Z) {
                    obj->active = 0;
                }
                obj->update_position = 1;
                break;
            }

    case OBJ_ENEMY_SWOOPER: {

        GameObject* player = &objects[0];

        // movement
        obj->x += obj->vx;
        obj->y += obj->vy;
        obj->z += obj->vz;

        // aim at player
        float dx = player->x - obj->x;
        float dy = player->y - obj->y;
        float dz = player->z - obj->z;

        

        float len = sqrtf(dx*dx + dy*dy + dz*dz);
        if (len < 0.01f) len = 0.01f;

        dx /= len;
        dy /= len;
        dz /= len;

        // fire once
        if (!obj->has_fired && obj->z < 50.0f) {

            spawn_enemy_bullet(obj->x, obj->y, obj->z, dx, dy, dz);

            obj->has_fired = 1;

            // parabola escape
            obj->vx = dx * -0.01f;
            obj->vy = 0.01f;
            obj->vz = -0.01f;
        }

        // curved retreat
        if (obj->has_fired) {

            obj->vy -= 0.005f;   // gravity curve
            obj->vx *= 0.101f;   // widening arc
            obj->vz -= 0.008f;   // accelerate away
        }

        // optional visual banking
        obj->rz = obj->vx * 0.15f;

        // cleanup
        obj->lifetime--;

        if (obj->lifetime <= 0) {
            obj->active = 0;
        }

        obj->update_position = 1;
        break;
    }



		}
	}

}

void dispatch_triangles() {
	//loop through the triangle buffer and dispatch all triangles to the buffer
}

void collision_detection_update() {
    if (game_paused) return;
    int i;
    int e;
    GameObject* player = &objects[0];

    // Check collisions from player bullets (9-16) vs enemy ships (40-49)
    for (i = 9; i <= 16; i++) {
        if (!objects[i].active) continue;
        
        float bx = objects[i].x;
        float by = objects[i].y;
        float bz = objects[i].z;

        for (e = 40; e <= 49; e++) {
            if (!objects[e].active) continue;

            if (point_in_box(bx, by, bz, objects[e].x, objects[e].y, objects[e].z, ENEMY_BB_HX, ENEMY_BB_HY, ENEMY_BB_HZ)) {
                objects[i].active = 0;
                objects[e].health--;

                printf("Enemy %d hit! Health: %d\n", e, objects[e].health);

                if (objects[e].health <= 0) {
					spawn_explosion(objects[e].x, objects[e].y, objects[e].z);
                    objects[e].active = 0;
                    // reset AI slot (slots are 0-indexed, objects are 1-indexed)
                    int slot = e - 1;
                    enemy[slot].state = CHASE;
                    enemy[slot].timer = 0;
                    printf("Enemy %d destroyed!\n", e);
                }
                break;
            }
            
        }

    }


    for (i = 17; i <= 24; i++) {
        if (!objects[i].active) continue;
        float bx = objects[i].x;
        float by = objects[i].y;
        float bz = objects[i].z;

        if (point_in_box(bx, by, bz,
                         player->x, player->y, player->z + PLAYER_BB_OZ,
                         PLAYER_BB_HX, PLAYER_BB_HY, PLAYER_BB_HZ)) {
            // hit player
            objects[i].active = 0;

            if (shield_active) {
                // Shield absorbs the hit
                shield_health -= SHIELD_HIT_COST;
                printf("Shield hit! Shield health: %d\n", shield_health);
                if (shield_health <= 0) {
                    shield_health  = 0;
                    shield_active  = false;
                    shield_cooldown = true;
                }
            } else {
                player->health--;
                printf("Player hit! Health: %d\n", player->health);
                if (player->health <= 0) {
                    game_paused = true;
                    printf("PLAYER DESTROYED - GAME OVER\n");
                    return;
                }
            }
        }
    }
    
    // rings heal player upon collision
    for (i = RING_SLOT; i < RING_SLOT + MAX_RINGS; i++) {
        if (!objects[i].active) continue;

        if (point_in_box(player->x, player->y, player->z,
                         objects[i].x, objects[i].y, objects[i].z,
                         RING_PASS_HX, RING_PASS_HY, RING_PASS_HZ)) {

            objects[i].active = 0;

            if (player->health < PLAYER_HITS_TO_DIE) {
                player->health += RING_HP_BONUS;
                if (player->health > PLAYER_HITS_TO_DIE)
                    player->health = PLAYER_HITS_TO_DIE;
                printf("Ring: +health! Health: %d\n", player->health);
            } else {
                printf("Ring: no effect (full health)\n");
            }
        }
    }

	// handle player death
	if (player->health <= 0) {
				if(player_dead == 0) {
					spawn_explosion(player->x, player->y, player->z);
					time_died = frame_counter;
					player_dead = 1;
					player->active = 0;
				}
				else if (frame_counter - time_died > 20) {
					//player->active = 0;
					game_paused = true;
				}
				
                //game_paused = true;
                printf("PLAYER DESTROYED - GAME OVER\n");
                return;
				

	}
}


//also ai-generated
int on_screen(float sx, float sy) {
    return sx >= -SCREEN_MARGIN && sx <= SCREEN_W + SCREEN_MARGIN &&
           sy >= -SCREEN_MARGIN && sy <= SCREEN_H + SCREEN_MARGIN;
}

//AI-GENERATED:
//this takes the gameobject, and iterates through all the triangles.
// for each triangle, it takes the points, and transforms those to be in the 3d camera
// space. After it does this, it projects those triangles onto the 2d space
// and then we check if anything is outside the camera bounds and discard.
// then, finally we send the triangles to the triangle double buffers

void project_object(GameObject* obj, Camera* cam) {

    float cx = cos(-cam->rx), sx = sin(-cam->rx);
    float cy = cos(-cam->ry), sy = sin(-cam->ry);
    float cz = cos(-cam->rz), sz = sin(-cam->rz);

    float sv[32][3];  // [i][0]=screen_x, [i][1]=screen_y, [i][2]=depth

	int i;
    for (i = 0; i < obj->vertex_count; i++) {

        // translate into camera space
        float x = obj->world_verts[i][0] - cam->x;
        float y = obj->world_verts[i][1] - cam->y;
        float z = obj->world_verts[i][2] - cam->z;

        // inverse camera rotation
        float x1 = x;
        float y1 = y * cx - z * sx;
        float z1 = y * sx + z * cx;

        float x2 =  x1 * cy + z1 * sy;
        float y2 =  y1;
        float z2 = -x1 * sy + z1 * cy;

        float x3 = x2 * cz - y2 * sz;
        float y3 = x2 * sz + y2 * cz;
        float z3 = z2;

        // mark as behind camera, skip projection
        if (z3 < NEAR_PLANE) {
            sv[i][2] = -1.0f;
            continue;
        }

        float f  = cam->FOV / z3;
        sv[i][0] = x3 * f + SCREEN_W / 2.0f;
        sv[i][1] = -y3 * f + SCREEN_H / 2.0f;
        sv[i][2] = z3;
    }

    // build triangles
	int t;
    for (t = 0; t < obj->triangle_count; t++) {
        int i0 = obj->triangles[t][0];
        int i1 = obj->triangles[t][1];
        int i2 = obj->triangles[t][2];

        // discard if any vertex is behind camera
        if (sv[i0][2] < 0 || sv[i1][2] < 0 || sv[i2][2] < 0) continue;

		if(!obj->extended_drawing_priviliges) {
        // discard if any vertex is off screen
        if (!on_screen(sv[i0][0], sv[i0][1])) continue;
        if (!on_screen(sv[i1][0], sv[i1][1])) continue;
        if (!on_screen(sv[i2][0], sv[i2][1])) continue;

		// discard if triangle has near-zero area (degenerate)
		float area = (float)((sv[i1][0] - sv[i0][0]) * (sv[i2][1] - sv[i0][1]) - 
							(sv[i2][0] - sv[i0][0]) * (sv[i1][1] - sv[i0][1]));

		if (area > -5.0f && area < 5.0f) continue;
		}

        // discard if buffer full
        if (triangle_counts[write_buf] >= MAX_TRIANGLES) break;

        Triangle2D* tri = &triangle_buffer[write_buf][triangle_counts[write_buf]];

		tri->v0_x = (int16_t)(sv[i0][0] * 32.0f);
		tri->v0_y = (int16_t)(sv[i0][1] * 32.0f);
		tri->v1_x = (int16_t)(sv[i1][0] * 32.0f);
		tri->v1_y = (int16_t)(sv[i1][1] * 32.0f);
		tri->v2_x = (int16_t)(sv[i2][0] * 32.0f);
		tri->v2_y = (int16_t)(sv[i2][1] * 32.0f);
        tri->color = obj->colors[t];
        tri->tag   = obj->tag;
        tri->depth = (sv[i0][2] + sv[i1][2] + sv[i2][2]) / 3.0f;

        triangle_counts[write_buf]++;
    }
}

//compare depth for z-order in triangles. This is to draw in order
int compare_depth(const void* a, const void* b) {
    Triangle2D* ta = (Triangle2D*)a;
    Triangle2D* tb = (Triangle2D*)b;
    // sort descending — furthest first so closest paints last
    if (tb->depth > ta->depth) return  1;
    if (tb->depth < ta->depth) return -1;
    return 0;
}


void projection_and_reorder() {
	//project from world to camera space
	//and send to a triangle buffer
	//sort through the triangle buffer and put triangles in z order
	int i;
	for (i = 0; i < MAX_OBJECTS; i++) {
    GameObject* obj = &objects[i];
    if (!obj->active) continue; //avoid any inactive 
	

	//write object to buffer space
	project_object(obj, &cam);
	}

	qsort(triangle_buffer[write_buf], triangle_counts[write_buf], sizeof(Triangle2D), compare_depth);

}

//AI-Assisted: adapted from our previous clear screen section
void send_clear_triangles() {
    Triangle2D clear1 = {
        .v0_x = 0,         .v0_y = 0,
        .v1_x = 319 << 6,  .v1_y = 0,
        .v2_x = 319 << 6,  .v2_y = 240 << 6,
        .color = 0,        // whatever your "background" color byte is
        .tag   = 0,
        .depth = 0
    };
    Triangle2D clear2 = {
        .v0_x = 0,         .v0_y = 0,
        .v1_x = 319 << 6,  .v1_y = 240 << 6,
        .v2_x = 0,         .v2_y = 240 << 6,
        .color = 0,
        .tag   = 1,
        .depth = 0
    };
    send_triangle(&clear1);
    send_triangle(&clear2);
}

//AI- ASssisted: make sure our triangles are clockwise
void ensure_clockwise(Triangle2D* tri) {
    // compute 2D cross product of edges v0->v1 and v0->v2
    int32_t ax = tri->v1_x - tri->v0_x;
    int32_t ay = tri->v1_y - tri->v0_y;
    int32_t bx = tri->v2_x - tri->v0_x;
    int32_t by = tri->v2_y - tri->v0_y;

    int32_t cross = ax * by - ay * bx;

    // if cross product is negative, winding is counter-clockwise — swap v1 and v2
    if (cross < 0) {
        int16_t tmp_x = tri->v1_x, tmp_y = tri->v1_y;
        tri->v1_x = tri->v2_x;
        tri->v1_y = tri->v2_y;
        tri->v2_x = tmp_x;
        tri->v2_y = tmp_y;
    }
}

//AI-Assisted
void dispatch() {
	send_clear_triangles();
	int i;
    for (i = 0; i < triangle_counts[read_buf]; i++) {
		Triangle2D* tri = &triangle_buffer[read_buf][i];
		tri->tag = i + 2;
		//printf("sending tri %d: v0=(%d,%d) v1=(%d,%d) v2=(%d,%d) color=%d\n",
            // i,
            // tri->v0_x >> 5, tri->v0_y >> 5,
            // tri->v1_x >> 5, tri->v1_y >> 5,
            // tri->v2_x >> 5, tri->v2_y >> 5,
            // tri->color);
		ensure_clockwise(tri);
		send_triangle(tri);
    }
	// printf("%d\n", triangle_counts[read_buf]);

    int hud_start_tag = triangle_counts[read_buf] + 2;
    send_hud(hud_start_tag);
    // swap once, outside the loop
    int tmp = write_buf; write_buf = read_buf; read_buf = tmp;
    triangle_counts[write_buf] = 0;   
}

//AI-modified code from our Python code.
//This runs the standard transform and rotation matrix to get the new points,
//based on the baseline vertice positions, the rotation and transformed position of the gameobject
void transform_vertices(GameObject* obj) {
    float cx = cos(obj->rx), sx = sin(obj->rx);
    float cy = cos(obj->ry), sy = sin(obj->ry);
    float cz = cos(obj->rz), sz = sin(obj->rz);

	int i;
    for (i = 0; i < obj->vertex_count; i++) {
        float x = obj->model_verts[i][0];
        float y = obj->model_verts[i][1];
        float z = obj->model_verts[i][2];

        // Rx
        float x1 = x;
        float y1 = y * cx - z * sx;
        float z1 = y * sx + z * cx;

        // Ry
        float x2 =  x1 * cy + z1 * sy;
        float y2 =  y1;
        float z2 = -x1 * sy + z1 * cy;

        // Rz
        float x3 = x2 * cz - y2 * sz;
        float y3 = x2 * sz + y2 * cz;
        float z3 = z2;

        // translate
        obj->world_verts[i][0] = x3 + obj->x;
        obj->world_verts[i][1] = y3 + obj->y;
        obj->world_verts[i][2] = z3 + obj->z;
    }
}

void vertice_update() {
	//go through gameobjects and apply transforms

		int i;
	for (i = 0; i < MAX_OBJECTS; i++) {
        GameObject* obj = &objects[i];
        if (!obj->active) continue; //avoid any inactive 
		if (!obj->update_position) continue;

        //transform_vertices(obj);
		transform_vertices(obj);
		obj->update_position = 0;
	}
}

void get_input() {


	if((*lw_pio_ps2 >> 0) & 1) {
		//key q pressed
		input_q = 1;
	}
	else {
		input_q = 0;
	}

	if((*lw_pio_ps2 >> 2) & 1) {
		//key e pressed
		input_e = 1;
	}
	else {
		input_e = 0;
	}

	if((*lw_pio_ps2 >> 6) & 1) {
		//key space pressed
		input_space = 1;
	}
	else {
		input_space = 0;
	}



		if((*lw_pio_ps2 >> 1) & 1) {
		//key w pressed
		input_w = 1;
	}
	else {
		input_w = 0;
	}

		if((*lw_pio_ps2 >> 4) & 1) {
		//key s pressed
		input_s = 1;
	}
	else {
		input_s = 0;
	}

		if((*lw_pio_ps2 >> 3) & 1) {
		//key a pressed
		input_a = 1;
	}
	else {
		input_a = 0;
	}

		if((*lw_pio_ps2 >> 5) & 1) {
		//key d pressed
		input_d = 1;
	}
	else {
		input_d = 0;
	}

    	if((*lw_pio_ps2 >> 7) & 1) {
		//key x pressed
		input_x = 1;
	}
	else {
		input_x = 0;
	}

    	if((*lw_pio_ps2 >> 8) & 1) {
		//key x pressed
		input_x = 1;
	}
	else {
		input_x = 0;
	}

    	if((*lw_pio_ps2 >> 9) & 1) {
		//key x pressed
		input_x = 1;
	}
	else {
		input_x = 0;
	}
}

void frame_update() {

	dispatch();
	get_input();

    if (!game_paused) {
        game_state_update();
        level_scheduler_update();
        object_update();
		vertice_update();
		collision_detection_update();
		projection_and_reorder();
    }

    //game pausing logic

    int x = 0;
    if (x == 0) {
        sleep(0.5);
        x = 1;
    }

	frame_counter += 1;
}

#define FP_SHIFT 20
#define FP_ONE   (1 << FP_SHIFT)


//create locks
pthread_mutex_t fpga_lock= PTHREAD_MUTEX_INITIALIZER;


#define TRUE 1
#define FALSE 0

char input_buffer[64];


//when a thread has this lock, it can control HPS->FPGA signals

// the two condition variables related to the mutex above
pthread_cond_t enter_cond ;
pthread_cond_t print_cond ;

// globals for perfromance
int count1, count2;



	
int main(void)
{

	if ((fd = open("/dev/mem", O_RDWR | O_SYNC)) == -1) {
        printf("ERROR: could not open /dev/mem\n");
        return 1;
    }

    // init_sdram_audio();
    // load_wav_to_sdram("output.wav");

    h2p_lw_virtual_base = mmap(NULL, HW_REGS_SPAN, PROT_READ | PROT_WRITE,
                                MAP_SHARED, fd, HW_REGS_BASE);
    if (h2p_lw_virtual_base == MAP_FAILED) {
        printf("ERROR: mmap lw bus failed\n");
        return 1;
    }

    lw_pio_v0            = (unsigned int *)(h2p_lw_virtual_base + 0x00);
    lw_pio_v1            = (unsigned int *)(h2p_lw_virtual_base + 0x10);
    lw_pio_v2            = (unsigned int *)(h2p_lw_virtual_base + 0x20);
    lw_pio_triangle_data = (unsigned int *)(h2p_lw_virtual_base + 0x30);
    lw_pio_ps2           = (unsigned int *)(h2p_lw_virtual_base + 0x40);
    lw_pio_frame_sync    = (unsigned int *)(h2p_lw_virtual_base + 0x50);

    lw_pio_audio_addr_start = (unsigned int *)(h2p_lw_virtual_base + 0x60);
    lw_pio_audio_addr_end   = (unsigned int *)(h2p_lw_virtual_base + 0x70);
    lw_pio_audio_vol        = (unsigned int *)(h2p_lw_virtual_base + 0x80);

    initialize();

    int frame_sync_prev = 0;
    while(1) {
        if(*lw_pio_frame_sync != frame_sync_prev) {
            frame_update();
            frame_sync_prev = *lw_pio_frame_sync;
        }
    }



}	



