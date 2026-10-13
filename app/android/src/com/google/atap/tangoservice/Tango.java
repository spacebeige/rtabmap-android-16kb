package com.google.atap.tangoservice;

import android.content.Context;
import android.content.Intent;

public class Tango {
    public static final int TANGO_INTENT_ACTIVITYCODE = 1001;
    public static final String PERMISSIONTYPE_MOTION_TRACKING = "MOTION_TRACKING";

    public static boolean hasPermission(Context context, String permission) {
        return false;
    }

    public static Intent getRequestPermissionIntent(String permission) {
        return new Intent();
    }
}
