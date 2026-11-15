#include "whisper_bridge.h"

#include <algorithm>
#include <cstring>
#include <memory>
#include <string>

#include "whisper.h"

extern "C" IDICTATION_EXPORT void *idictation_whisper_open(
    const char *model_path) {
  if (model_path == nullptr || model_path[0] == '\0') return nullptr;
  return whisper_init_from_file(model_path);
}

extern "C" IDICTATION_EXPORT int32_t idictation_whisper_transcribe(
    void *context,
    const float *samples,
    int32_t sample_count,
    uint8_t *output,
    int32_t output_capacity) {
  if (context == nullptr || samples == nullptr || sample_count <= 0 ||
      output == nullptr || output_capacity <= 1) {
    return -1;
  }
  auto *whisper = static_cast<whisper_context *>(context);
  auto params = whisper_full_default_params(WHISPER_SAMPLING_GREEDY);
  params.print_progress = false;
  params.print_realtime = false;
  params.print_timestamps = false;
  params.print_special = false;
  params.translate = false;
  params.language = "en";
  if (whisper_full(whisper, params, samples, sample_count) != 0) return -2;

  std::string text;
  const int count = whisper_full_n_segments(whisper);
  for (int index = 0; index < count; ++index) {
    const char *segment = whisper_full_get_segment_text(whisper, index);
    if (segment != nullptr) text += segment;
  }
  const auto copied = std::min<size_t>(text.size(), output_capacity - 1);
  if (text.size() >= static_cast<size_t>(output_capacity)) return -3;
  std::memcpy(output, text.data(), copied);
  output[copied] = '\0';
  return 0;
}

extern "C" IDICTATION_EXPORT void idictation_whisper_close(void *context) {
  if (context != nullptr) {
    whisper_free(static_cast<whisper_context *>(context));
  }
}
