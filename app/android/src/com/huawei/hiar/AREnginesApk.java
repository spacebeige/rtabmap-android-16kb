package com.huawei.hiar;

import android.content.Context;

public class AREnginesApk {
    public enum ARAvailability {
        UNKNOWN_ERROR,
        UNKNOWN_CHECKING,
        UNKNOWN_TIMED_OUT,
        UNSUPPORTED_DEVICE_NOT_CAPABLE,
        SUPPORTED_NOT_INSTALLED,
        SUPPORTED_APK_TOO_OLD,
        SUPPORTED_INSTALLED;

        public boolean isTransient() {
            return false;
        }

        public boolean isSupported() {
            return false;
        }
    }

    public static ARAvailability checkAvailability(Context context) {
        return ARAvailability.UNSUPPORTED_DEVICE_NOT_CAPABLE;
    }
}
