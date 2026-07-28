#include <android/bitmap.h>
#include <jni.h>

#include <cerrno>
#include <cstdint>
#include <cstdio>
#include <dlfcn.h>
#include <fcntl.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>

namespace {

using CompressWriteFunction = bool (*)(void*, const void*, size_t);

using CompressFunction = int (*)(
    const AndroidBitmapInfo*,
    int32_t,
    const void*,
    int32_t,
    int32_t,
    void*,
    CompressWriteFunction);

bool writeCompressed(void* context, const void* data, size_t size) {
  auto* output = static_cast<FILE*>(context);
  return fwrite(data, 1, size, output) == size;
}

}  // namespace

extern "C" JNIEXPORT jint JNICALL
Java_com_melikecakmakoglu_analog_1lab_NativeTileEncoder_compress(
    JNIEnv* env,
    jobject,
    jstring raw_path,
    jint width,
    jint height,
    jstring output_path,
    jint format,
    jint quality) {
  if (width <= 0 || height <= 0) return ANDROID_BITMAP_RESULT_BAD_PARAMETER;
  const char* raw_chars = env->GetStringUTFChars(raw_path, nullptr);
  const char* output_chars = env->GetStringUTFChars(output_path, nullptr);
  if (raw_chars == nullptr || output_chars == nullptr) {
    if (raw_chars != nullptr) env->ReleaseStringUTFChars(raw_path, raw_chars);
    if (output_chars != nullptr) {
      env->ReleaseStringUTFChars(output_path, output_chars);
    }
    return ANDROID_BITMAP_RESULT_ALLOCATION_FAILED;
  }

  const int raw_fd = open(raw_chars, O_RDONLY | O_CLOEXEC);
  const size_t byte_count =
      static_cast<size_t>(width) * static_cast<size_t>(height) * 4U;
  void* pixels = raw_fd < 0
                     ? MAP_FAILED
                     : mmap(nullptr, byte_count, PROT_READ, MAP_SHARED, raw_fd, 0);
  FILE* output = fopen(output_chars, "wb");
  int result = ANDROID_BITMAP_RESULT_BAD_PARAMETER;

  void* library = dlopen("libjnigraphics.so", RTLD_NOW | RTLD_LOCAL);
  auto compress = library == nullptr
                      ? nullptr
                      : reinterpret_cast<CompressFunction>(
                            dlsym(library, "AndroidBitmap_compress"));
  if (pixels != MAP_FAILED && output != nullptr && compress != nullptr) {
    AndroidBitmapInfo info{};
    info.width = static_cast<uint32_t>(width);
    info.height = static_cast<uint32_t>(height);
    info.stride = static_cast<uint32_t>(width) * 4U;
    info.format = ANDROID_BITMAP_FORMAT_RGBA_8888;
    info.flags = ANDROID_BITMAP_FLAGS_ALPHA_OPAQUE;
    result = compress(
        &info,
        0,
        pixels,
        format,
        quality,
        output,
        writeCompressed);
  }

  if (output != nullptr) {
    if (fflush(output) != 0 && result == ANDROID_BITMAP_RESULT_SUCCESS) {
      result = ANDROID_BITMAP_RESULT_BAD_PARAMETER;
    }
    fclose(output);
  }
  if (pixels != MAP_FAILED) munmap(pixels, byte_count);
  if (raw_fd >= 0) close(raw_fd);
  if (library != nullptr) dlclose(library);
  if (result != ANDROID_BITMAP_RESULT_SUCCESS) unlink(output_chars);
  env->ReleaseStringUTFChars(raw_path, raw_chars);
  env->ReleaseStringUTFChars(output_path, output_chars);
  return result;
}
