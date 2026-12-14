package com.andrerinas.openheadunit.aap

/** ARM64 test implementation; callers fall back to Kotlin if the native library is unavailable. */
object RustFraming {
    val available: Boolean = try {
        System.loadLibrary("headunit_framing")
        true
    } catch (_: UnsatisfiedLinkError) {
        false
    }
    external fun nativeIsLast(flags: Int): Boolean
    external fun nativeCarriesTotalLength(flags: Int): Boolean
    external fun nativeCarriesMessageType(flags: Int): Boolean
    external fun nativeCompletesMediaData(type: Int, flags: Int): Boolean
}
