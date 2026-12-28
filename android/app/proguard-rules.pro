# The advertising SDK brings WorkManager 2.7 with Room 2.2.5. Room creates its
# database class by name, but its own rule keeps only the class. R8 then removes
# the constructor, and the app crashes at the start.
-keep class * extends androidx.room.RoomDatabase { <init>(); }
