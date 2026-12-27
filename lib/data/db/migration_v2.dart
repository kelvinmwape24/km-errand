// Run once: add new columns to errands table
// In database_helper.dart bump version to 2 and in onUpgrade add:
// await db.execute('ALTER TABLE errands ADD COLUMN route TEXT NOT NULL DEFAULT "campusToTown"');
// await db.execute('ALTER TABLE errands ADD COLUMN size TEXT NOT NULL DEFAULT "small"');
// await db.execute('ALTER TABLE errands ADD COLUMN budget_type TEXT NOT NULL DEFAULT "typed"');
// await db.execute('ALTER TABLE errands ADD COLUMN budget_photo_path TEXT');
// await db.execute('ALTER TABLE errands ADD COLUMN lat REAL');
// await db.execute('ALTER TABLE errands ADD COLUMN lng REAL');
