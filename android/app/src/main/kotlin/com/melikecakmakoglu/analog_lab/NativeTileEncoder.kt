package com.melikecakmakoglu.analog_lab

internal object NativeTileEncoder {
    init {
        System.loadLibrary("analog_lab_native")
    }

    external fun compress(
        rawPath: String,
        width: Int,
        height: Int,
        outputPath: String,
        format: Int,
        quality: Int,
    ): Int
}
