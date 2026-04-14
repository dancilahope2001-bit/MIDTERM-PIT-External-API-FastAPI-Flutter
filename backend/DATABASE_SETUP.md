# MongoDB Compass Setup

This project already uses MongoDB in the backend:

- Database: `login_db`
- Collection: `user`
- Required fields: `email`, `password`

## Option 1: Create it manually in MongoDB Compass

1. Open MongoDB Compass.
2. Click `Add new connection`.
3. Use this connection string:

```text
mongodb://127.0.0.1:27017
```

4. Click `Save & Connect`.
5. Click `+ Create database`.
6. Enter:
   - Database Name: `login_db`
   - Collection Name: `user`
7. Open the `user` collection.
8. Click `Add Data` > `Insert Document`.
9. Insert this sample user:

```json
{
  "email": "student@example.com",
  "password": "123456"
}
```

## Option 2: Use the included Mongo script

Run the contents of `backend/mongodb_setup.js` in MongoDB Shell or Compass playground.

It will:

- create `login_db`
- create the `user` collection
- add one sample account
- create a unique index on `email`

## Option 3: Seed from Python

After MongoDB is running, open the `backend` folder and run:

```powershell
python seed_user.py student@example.com 123456
```

That script writes to:

- database: `login_db`
- collection: `user`

## Backend environment

Copy `backend/.env.example` to `backend/.env` and update values if needed.

Default local MongoDB:

```text
MONGO_DETAILS=mongodb://127.0.0.1:27017
```
