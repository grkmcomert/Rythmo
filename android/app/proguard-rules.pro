# WorkManager (reklam SDK'sı kullanır) Room veritabanını reflection ile açar; R8 silerse uygulama açılışta çöker.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }
