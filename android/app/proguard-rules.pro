# Room (used by WorkManager, pulled in by google_mobile_ads) creates its
# generated *_Impl database classes via reflection. R8 full mode strips their
# no-arg constructor otherwise, crashing the release build at startup with
# "Failed to create an instance of androidx.work.impl.WorkDatabase".
-keep class * extends androidx.room.RoomDatabase { <init>(); }
