#include <android/bitmap.h>
#include <android/data_space.h>
#include <android/log.h>
#include <jni.h>

#include <cerrno>
#include <cstdint>
#include <cstdio>
#include <dlfcn.h>
#include <fcntl.h>
#include <limits>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>

namespace {

constexpr char kLogTag[] = "AnalogLabNative";

constexpr jint kErrorRawOpen = -101;
constexpr jint kErrorRawStat = -102;
constexpr jint kErrorRawSize = -103;
constexpr jint kErrorMap = -104;
constexpr jint kErrorOutputOpen = -105;
constexpr jint kErrorLibraryOpen = -106;
constexpr jint kErrorSymbolMissing = -107;
constexpr jint kErrorFlush = -108;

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
  if (output == nullptr || data == nullptr) {
    return false;
  }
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
  if (env == nullptr || raw_path == nullptr || output_path == nullptr) {
    return ANDROID_BITMAP_RESULT_BAD_PARAMETER;
  }

  if (width <= 0 || height <= 0) {
    return ANDROID_BITMAP_RESULT_BAD_PARAMETER;
  }

  if (format != ANDROID_BITMAP_COMPRESS_FORMAT_JPEG &&
      format != ANDROID_BITMAP_COMPRESS_FORMAT_PNG) {
    return ANDROID_BITMAP_RESULT_BAD_PARAMETER;
  }

  if (quality < 0 || quality > 100) {
    return ANDROID_BITMAP_RESULT_BAD_PARAMETER;
  }

  const uint64_t pixel_count =
      static_cast<uint64_t>(width) * static_cast<uint64_t>(height);

  if (pixel_count >
      static_cast<uint64_t>(std::numeric_limits<size_t>::max() / 4U)) {
    return kErrorRawSize;
  }

  const size_t byte_count = static_cast<size_t>(pixel_count * 4U);

  const char* raw_chars = env->GetStringUTFChars(raw_path, nullptr);
  const char* output_chars = env->GetStringUTFChars(output_path, nullptr);

  if (raw_chars == nullptr || output_chars == nullptr) {
    if (raw_chars != nullptr) {
      env->ReleaseStringUTFChars(raw_path, raw_chars);
    }
    if (output_chars != nullptr) {
      env->ReleaseStringUTFChars(output_path, output_chars);
    }
    return ANDROID_BITMAP_RESULT_ALLOCATION_FAILED;
  }

  int raw_fd = -1;
  void* pixels = MAP_FAILED;
  FILE* output = nullptr;
  void* library = nullptr;

  const auto cleanup = [&](jint code) -> jint {
    if (output != nullptr) {
      fclose(output);
      output = nullptr;
    }

    if (pixels != MAP_FAILED) {
      munmap(pixels, byte_count);
      pixels = MAP_FAILED;
    }

    if (raw_fd >= 0) {
      close(raw_fd);
      raw_fd = -1;
    }

    if (library != nullptr) {
      dlclose(library);
      library = nullptr;
    }

    if (code != ANDROID_BITMAP_RESULT_SUCCESS) {
      unlink(output_chars);
    }

    env->ReleaseStringUTFChars(raw_path, raw_chars);
    env->ReleaseStringUTFChars(output_path, output_chars);

    return code;
  };

  raw_fd = open(raw_chars, O_RDONLY | O_CLOEXEC);
  if (raw_fd < 0) {
    __android_log_print(
        ANDROID_LOG_ERROR,
        kLogTag,
        "Ham RGBA dosyası açılamadı. errno=%d",
        errno);
    return cleanup(kErrorRawOpen);
  }

  struct stat raw_stat {};
  if (fstat(raw_fd, &raw_stat) != 0) {
    __android_log_print(
        ANDROID_LOG_ERROR,
        kLogTag,
        "Ham RGBA dosya boyutu okunamadı. errno=%d",
        errno);
    return cleanup(kErrorRawStat);
  }

  if (raw_stat.st_size < static_cast<off_t>(byte_count)) {
    __android_log_print(
        ANDROID_LOG_ERROR,
        kLogTag,
        "Ham RGBA dosyası eksik. beklenen=%zu gerçek=%lld",
        byte_count,
        static_cast<long long>(raw_stat.st_size));
    return cleanup(kErrorRawSize);
  }

#if defined(POSIX_FADV_SEQUENTIAL)
  posix_fadvise(
      raw_fd,
      0,
      static_cast<off_t>(byte_count),
      POSIX_FADV_SEQUENTIAL);
#endif

  pixels = mmap(
      nullptr,
      byte_count,
      PROT_READ,
      MAP_SHARED,
      raw_fd,
      0);

  if (pixels == MAP_FAILED) {
    __android_log_print(
        ANDROID_LOG_ERROR,
        kLogTag,
        "Ham RGBA mmap başarısız. errno=%d",
        errno);
    return cleanup(kErrorMap);
  }

#if defined(MADV_SEQUENTIAL)
  madvise(pixels, byte_count, MADV_SEQUENTIAL);
#endif

  library = dlopen("libjnigraphics.so", RTLD_NOW | RTLD_LOCAL);
  if (library == nullptr) {
    const char* error = dlerror();
    __android_log_print(
        ANDROID_LOG_ERROR,
        kLogTag,
        "libjnigraphics açılamadı: %s",
        error == nullptr ? "bilinmeyen hata" : error);
    return cleanup(kErrorLibraryOpen);
  }

  dlerror();

  const auto compress = reinterpret_cast<CompressFunction>(
      dlsym(library, "AndroidBitmap_compress"));

  const char* symbol_error = dlerror();
  if (compress == nullptr || symbol_error != nullptr) {
    __android_log_print(
        ANDROID_LOG_ERROR,
        kLogTag,
        "AndroidBitmap_compress sembolü bulunamadı: %s",
        symbol_error == nullptr ? "bilinmeyen hata" : symbol_error);
    return cleanup(kErrorSymbolMissing);
  }

  output = fopen(output_chars, "wb");
  if (output == nullptr) {
    __android_log_print(
        ANDROID_LOG_ERROR,
        kLogTag,
        "Çıktı dosyası açılamadı. errno=%d",
        errno);
    return cleanup(kErrorOutputOpen);
  }

  // Büyük görüntülerde çok küçük fwrite çağrılarını azaltır.
  setvbuf(output, nullptr, _IOFBF, 1024U * 1024U);

  AndroidBitmapInfo info {};
  info.width = static_cast<uint32_t>(width);
  info.height = static_cast<uint32_t>(height);
  info.stride = static_cast<uint32_t>(width) * 4U;
  info.format = ANDROID_BITMAP_FORMAT_RGBA_8888;
  info.flags = ANDROID_BITMAP_FLAGS_ALPHA_OPAQUE;

  // ADATASPACE_UNKNOWN (0), RGBA_8888 encode sırasında bazı Android
  // sürümlerinde BAD_PARAMETER (-1) döndürür. Yüzeyimiz sRGB'dir.
  jint result = compress(
      &info,
      ADATASPACE_SRGB,
      pixels,
      format,
      quality,
      output,
      writeCompressed);

  if (result != ANDROID_BITMAP_RESULT_SUCCESS) {
    __android_log_print(
        ANDROID_LOG_ERROR,
        kLogTag,
        "AndroidBitmap_compress başarısız. sonuç=%d format=%d kalite=%d "
        "boyut=%dx%d stride=%u dataspace=%d",
        result,
        format,
        quality,
        width,
        height,
        info.stride,
        static_cast<int>(ADATASPACE_SRGB));

    return cleanup(result);
  }

  if (fflush(output) != 0) {
    __android_log_print(
        ANDROID_LOG_ERROR,
        kLogTag,
        "Çıktı flush başarısız. errno=%d",
        errno);

    return cleanup(kErrorFlush);
  }

  return cleanup(ANDROID_BITMAP_RESULT_SUCCESS);
}
