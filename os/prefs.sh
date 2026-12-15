f=shared_prefs/settings.xml
sed -i -e '/external-power-disconnect/d' -e '/"fps-limit"/d' -e 's#</map>#    <boolean name="external-power-disconnect" value="true" />\n    <int name="external-power-disconnect-delay-seconds" value="300" />\n    <int name="fps-limit" value="30" />\n</map>#' $f
kill -9 $(pidof com.andrerinas.headunitrevived.rusttest)
