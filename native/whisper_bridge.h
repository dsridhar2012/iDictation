#pragma once

#include <stdint.h>

#if defined(_WIN32)
#define IDICTATION_EXPORT __declspec(dllexport)
#else
#define IDICTATION_EXPORT __attribute__((visibility("default")))
#endif

#ifdef __cplusplus
extern "C" {
#endif

IDICTATION_EXPORT void *idictation_whisper_open(const char *model_path);
IDICTATION_EXPORT int32_t idictation_whisper_transcribe(
    void *context,
    const float *samples,
    int32_t sample_count,
    uint8_t *output,
    int32_t output_capacity);
IDICTATION_EXPORT void idictation_whisper_close(void *context);

#ifdef __cplusplus
}
#endif
