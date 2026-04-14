import os
import random
from pathlib import Path

import resend
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from motor.motor_asyncio import AsyncIOMotorClient
from pydantic import BaseModel


def load_local_env() -> None:
    env_path = Path(__file__).with_name('.env')
    if not env_path.exists():
        return

    for line in env_path.read_text().splitlines():
        line = line.strip()
        if not line or line.startswith('#') or '=' not in line:
            continue
        key, value = line.split('=', 1)
        os.environ.setdefault(key.strip(), value.strip())


load_local_env()

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=['*'],
    allow_credentials=True,
    allow_methods=['*'],
    allow_headers=['*'],
)

mongo_details = os.getenv('MONGO_DETAILS', 'mongodb://127.0.0.1:27017')
client = AsyncIOMotorClient(mongo_details)
db = client.login_db
user_collection = db.user

resend.api_key = os.getenv('RESEND_API_KEY', '')
otp_storage: dict[str, str] = {}


class LoginRequest(BaseModel):
    email: str
    password: str


class VerifyRequest(BaseModel):
    email: str
    otp_code: str


@app.get('/')
async def root():
    return {
        'status': 'Server is running',
        'documentation': 'Visit http://127.0.0.1:8000/docs to test the API',
    }


@app.post('/login')
async def login(request: LoginRequest):
    user = await user_collection.find_one({
        'email': request.email,
        'password': request.password,
    })

    if not user:
        raise HTTPException(status_code=401, detail='Invalid email or password')

    otp = str(random.randint(100000, 999999))
    otp_storage[request.email] = otp

    try:
        if not resend.api_key:
            raise RuntimeError('RESEND_API_KEY is not configured.')

        resend.Emails.send({
            'from': 'onboarding@resend.dev',
            'to': request.email,
            'subject': 'Your Login OTP',
            'html': f'<strong>Hello, your OTP is: {otp}</strong>',
        })
    except Exception as exc:
        print(f'Error sending email: {exc}')
        print(f'DEBUG OTP for {request.email}: {otp}')

    return {
        'message': 'User found. OTP sent to your email (Check console if email fails).'
    }


@app.post('/verify-otp')
async def verify_otp(request: VerifyRequest):
    stored_otp = otp_storage.get(request.email)

    if stored_otp and stored_otp == request.otp_code:
        del otp_storage[request.email]
        return {'message': 'Login Successful!', 'status': 'success'}

    raise HTTPException(status_code=400, detail='Invalid or expired OTP')
