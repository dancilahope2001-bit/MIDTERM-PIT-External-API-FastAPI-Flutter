# dancila_otp

Flutter OTP login app with a FastAPI backend and MongoDB user storage.

## MongoDB database used by this project

The backend is already configured to use:

- Database: `login_db`
- Collection: `user`

See `backend/DATABASE_SETUP.md` for Compass setup steps and sample data.

## Backend notes

The backend reads MongoDB from:

```text
backend/.env
```

Example:

```text
MONGO_DETAILS=mongodb://127.0.0.1:27017
RESEND_API_KEY=
```
