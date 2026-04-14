import asyncio
import os
import sys
from pathlib import Path

from motor.motor_asyncio import AsyncIOMotorClient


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


async def main() -> None:
    if len(sys.argv) != 3:
        print('Usage: python seed_user.py <email> <password>')
        raise SystemExit(1)

    load_local_env()
    email = sys.argv[1].strip()
    password = sys.argv[2].strip()

    client = AsyncIOMotorClient(os.getenv('MONGO_DETAILS', 'mongodb://127.0.0.1:27017'))
    collection = client.login_db.user

    result = await collection.update_one(
        {'email': email},
        {'$set': {'email': email, 'password': password}},
        upsert=True,
    )

    print(f'User ready for login: {email}')
    print(f'Matched: {result.matched_count}, modified: {result.modified_count}, upserted: {result.upserted_id}')
    client.close()


if __name__ == '__main__':
    asyncio.run(main())
