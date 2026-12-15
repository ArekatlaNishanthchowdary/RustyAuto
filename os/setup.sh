#!/system/bin/sh
# Runs as root on every boot: makes Open Headunit the home screen.
P=com.andrerinas.headunitrevived.rusttest
HOME_ALIAS=$P/com.andrerinas.openheadunit.CarLauncherAlias
DONE=/data/local/aa_setup_done

if [ ! -e $DONE ]; then
    settings put global device_provisioned 1
    settings put secure user_setup_complete 1
    settings put global development_settings_enabled 1
    settings put global heads_up_notifications_enabled 0
    locksettings set-disabled true
    cmd alarm set-timezone Asia/Kolkata
    cmd location set-location-enabled true
    cmd overlay enable-exclusive --category com.android.internal.systemui.navbar.gestural
    appops set $P SYSTEM_ALERT_WINDOW allow
    appops set $P WRITE_SETTINGS allow
    dumpsys deviceidle whitelist +$P
    touch $DONE
fi

# Every boot, so a change made inside the app cannot leave the phone without a home screen.
pm enable $HOME_ALIAS
cmd package set-home-activity $HOME_ALIAS
# Keep Files out of the app list; the file picker it provides still works.
pm disable com.android.documentsui/.LauncherActivity
am start -a android.intent.action.MAIN -c android.intent.category.HOME
log -t aa_setup "ready"
