use('login_db');

db.createCollection('user');

db.user.updateOne(
  { email: 'student@example.com' },
  {
    $set: {
      email: 'student@example.com',
      password: '123456',
    },
  },
  { upsert: true }
);

db.user.createIndex({ email: 1 }, { unique: true });
