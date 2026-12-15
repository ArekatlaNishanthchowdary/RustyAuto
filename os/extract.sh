W=${W:?set W to the work folder that holds backup/, src/ and out/}
mkdir -p /tmp/aa; grep -q " /tmp/aa " /proc/mounts || mount -t tmpfs -o size=9G tmpfs /tmp/aa; cd /tmp/aa || exit 1
ext(){ dd if=$W/backup/super.img of=$1.img bs=1M iflag=skip_bytes,count_bytes skip=$(($2*512)) count=$3 2>/dev/null; echo "$1: $(e2fsck -fn $1.img 2>&1 | tail -1)"; mkdir -p $1; mount -o loop,ro $1.img $1 || echo "mount $1 failed"; }
ext system 2048 2673295360; ext product 6676592 1097211904; ext system_ext 8819584 421044224
ls -l *.img; ls system | tr '\n' ' '
for d in system/system/app system/system/priv-app product/app product/priv-app system_ext/app system_ext/priv-app; do echo "## $d"; (cd $d; du -sm * | awk '{print $2":"$1}' | tr "\n" " "); echo; done
ls product/overlay | grep -iE "gms|google"; ls product/etc/permissions product/etc/sysconfig system_ext/etc/permissions | tr "\n" " "
grep -HE "setupwizard|usb.config|timezone|adb" system/system/build.prop product/etc/build.prop system_ext/etc/build.prop
