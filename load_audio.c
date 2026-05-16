#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <sys/mman.h>
#include <stdint.h>
#include <unistd.h>

#define SDRAM_BASE   0xC0000000
#define SDRAM_SPAN   0x04000000
#define AUDIO_OFFSET 0x00010000

#define CHUNK_SIZE   1024
#define PRINT_EVERY  64

int main(int argc, char* argv[]) {

    const char* wav_filename = (argc > 1) ? argv[1] : "output.wav";

    printf("WAV loader — loading %s into SDRAM\n", wav_filename);
    fflush(stdout);

    int fd = open("/dev/mem", O_RDWR | O_SYNC);
    if (fd < 0) { perror("open /dev/mem"); return 1; }

    volatile uint16_t* sdram = (volatile uint16_t*)mmap(
        NULL, SDRAM_SPAN, PROT_READ | PROT_WRITE,
        MAP_SHARED, fd, SDRAM_BASE
    );
    if (sdram == MAP_FAILED) { perror("mmap"); return 1; }

    printf("SDRAM mapped OK\n");
    fflush(stdout);

    FILE* wav = fopen(wav_filename, "rb");
    if (!wav) { perror("fopen"); return 1; }

    uint8_t header[12];
    fread(header, 1, 12, wav);
    if (memcmp(header, "RIFF", 4) != 0 || memcmp(header + 8, "WAVE", 4) != 0) {
        printf("ERROR: not a WAV file\n");
        fclose(wav); return 1;
    }




    volatile uint16_t* test = (volatile uint16_t*)((uint8_t*)sdram + AUDIO_OFFSET);
    test[0] = 0xDEAD;
    test[1] = 0xBEEF;
    test[2] = 0xCAFE;
    test[3] = 0xBABE;
    __sync_synchronize();
    printf("Direct test: %04X %04X %04X %04X\n",
        test[0], test[1], test[2], test[3]);

    test[0]     = 0xAAAA;
    test[100]   = 0xBBBB;
    test[1000]  = 0xCCCC;
    test[10000] = 0xDDDD;
    __sync_synchronize();
    printf("Stride: %04X %04X %04X %04X\n",
        test[0], test[100], test[1000], test[10000]);

    test[0] = 0xDEAD; __sync_synchronize();
    uint16_t r0 = test[0];
    test[1] = 0xBEEF; __sync_synchronize();
    uint16_t r0b = test[0];
    uint16_t r1  = test[1];
    test[2] = 0xCAFE; __sync_synchronize();
    uint16_t r0c = test[0]; uint16_t r1c = test[1]; uint16_t r2 = test[2];
    printf("After w0: r0=%04X\n", r0);
    printf("After w1: r0=%04X r1=%04X\n", r0b, r1);
    printf("After w2: r0=%04X r1=%04X r2=%04X\n", r0c, r1c, r2);



    uint16_t num_channels = 0, bits_per_sample = 0;
    uint32_t sample_rate = 0, data_size = 0;
    char chunk_id[4];
    uint32_t chunk_size;

    while (fread(chunk_id, 1, 4, wav) == 4) {
        fread(&chunk_size, 4, 1, wav);
        if (memcmp(chunk_id, "fmt ", 4) == 0) {
            uint8_t fmt[16];
            fread(fmt, 1, 16, wav);
            num_channels    = *(uint16_t*)(fmt + 2);
            sample_rate     = *(uint32_t*)(fmt + 4);
            bits_per_sample = *(uint16_t*)(fmt + 14);
            if (chunk_size > 16) fseek(wav, chunk_size - 16, SEEK_CUR);
        }
        else if (memcmp(chunk_id, "data", 4) == 0) {
            data_size = chunk_size;
            break;
        }
        else fseek(wav, chunk_size, SEEK_CUR);
    }

    if (data_size == 0) { printf("ERROR: no data chunk\n"); fclose(wav); return 1; }

    // check actual file size
    long pos = ftell(wav);
    fseek(wav, 0, SEEK_END);
    long actual = ftell(wav) - pos;
    fseek(wav, pos, SEEK_SET);
    if ((uint32_t)actual < data_size) {
        printf("WARNING: header says %u but only %ld bytes remain, using actual\n",
               data_size, actual);
        data_size = (uint32_t)actual;
    }

    printf("WAV: %u Hz, %u ch, %u-bit, %u bytes\n",
           sample_rate, num_channels, bits_per_sample, data_size);
    fflush(stdout);

    uint8_t* tmp = malloc(data_size);
    if (!tmp) { printf("ERROR: malloc failed\n"); fclose(wav); return 1; }

    size_t bytes_read = fread(tmp, 1, data_size, wav);
    fclose(wav);
    printf("Read %zu bytes from file\n", bytes_read);
    fflush(stdout);

    uint8_t* dst = (uint8_t*)sdram + AUDIO_OFFSET;
    size_t remaining = bytes_read;
    size_t offset = 0;
    int chunk_num = 0;

    printf("Copying to SDRAM...\n");
    fflush(stdout);

    while (remaining > 0) {
        size_t this_chunk = remaining < CHUNK_SIZE ? remaining : CHUNK_SIZE;
        memcpy(dst + offset, tmp + offset, this_chunk);
        offset    += this_chunk;
        remaining -= this_chunk;
        chunk_num++;
        //usleep(500);

        if (chunk_num % PRINT_EVERY == 0) {
            printf("  %zu / %zu bytes (%.1f%%)\n",
                   offset, bytes_read,
                   100.0f * (float)offset / (float)bytes_read);
            fflush(stdout);
        }
    }

    free(tmp);

    // verify BEFORE unmapping
    uint16_t* verify = (uint16_t*)((uint8_t*)sdram + AUDIO_OFFSET);
    size_t total_bytes = 0x11FBEB2 - 0x8000;
    size_t total_words = total_bytes / sizeof(uint16_t);
    size_t step = total_words / 100;  // 100 sample points across the whole region

    printf("Sampling %zu words total, every %zu words:\n", total_words, step);
    size_t i;
    for (i = 0; i < total_words; i += step) {
        printf("  [%8zu / 0x%08zx]: %04X", i, i * sizeof(uint16_t), verify[i]);
        // Print a few neighbours to catch partial writes / alignment issues
        if (i + 1 < total_words) printf(" %04X", verify[i + 1]);
        if (i + 2 < total_words) printf(" %04X", verify[i + 2]);
        printf("\n");
    }
    // Always print the very last word so you can see the tail
    printf("  [LAST / 0x%08zx]: %04X\n",
        (total_words - 1) * sizeof(uint16_t), verify[total_words - 1]);
    fflush(stdout);

    return 0;
}