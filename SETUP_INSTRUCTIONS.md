# 🚀 Masumi Payment Service - Setup Instructions

**Location**: `/home/js/CascadeProjects/utils_Cardano_EIA/masumi-payment-service`  
**Version**: 0.24.0  
**Status**: Ready to Configure

---

## 📋 Prerequisites Checklist

- [x] Node.js v22.18.0 ✓ (Installed)
- [x] npm 10.9.3 ✓ (Installed)
- [ ] PostgreSQL 15+ (Need to install)
- [ ] Blockfrost API key (Get from https://blockfrost.io)
- [ ] Docker (Optional - for easier PostgreSQL setup)

---

## 🎯 Quick Setup Options

### Option A: Using Docker for PostgreSQL (Recommended - Easiest)

```bash
# 1. Start Docker daemon (if not running)
sudo systemctl start docker

# 2. Run PostgreSQL container
docker run -d \
  --name masumi-postgres \
  -e POSTGRES_PASSWORD=masumi_secure_pass \
  -e POSTGRES_USER=masumi \
  -e POSTGRES_DB=masumi_payment \
  -p 5432:5432 \
  postgres:15

# 3. Verify it's running
docker ps | grep masumi-postgres
```

### Option B: Install PostgreSQL Locally

```bash
# Install PostgreSQL on Ubuntu/Debian
sudo apt update
sudo apt install postgresql postgresql-contrib

# Start PostgreSQL service
sudo systemctl start postgresql
sudo systemctl enable postgresql

# Create database
sudo -u postgres createdb masumi_payment
sudo -u postgres psql -c "CREATE USER masumi WITH PASSWORD 'masumi_secure_pass';"
sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE masumi_payment TO masumi;"
```

---

## 🔧 Step-by-Step Installation

### Step 1: Configure Environment Variables

```bash
cd /home/js/CascadeProjects/utils_Cardano_EIA/masumi-payment-service

# Copy environment template
cp .env.example .env

# Edit the .env file
nano .env  # or use your favorite editor
```

**Required changes in `.env`:**

```ini
# Database Configuration
DATABASE_URL="postgresql://masumi:masumi_secure_pass@localhost:5432/masumi_payment?schema=public"

# Security Keys
ENCRYPTION_KEY="your_secure_32_character_key_here_12345678"  # CHANGE THIS!
ADMIN_KEY="your_very_secure_admin_password_15_chars_min"     # CHANGE THIS!

# Blockfrost API (get from https://blockfrost.io)
BLOCKFROST_API_KEY_PREPROD="your_preprod_api_key_here"
BLOCKFROST_API_KEY_MAINNET="your_mainnet_api_key_here"  # Optional

# Seed Configuration
SEED_ONLY_IF_EMPTY=True

# Network Configuration
PORT=3001
```

**How to get Blockfrost API key:**
1. Go to https://blockfrost.io
2. Sign up (free account)
3. Create project for "Cardano Preprod"
4. Copy the API key

### Step 2: Install Dependencies

```bash
npm install
```

This will install all required packages including:
- Express.js (web framework)
- Prisma (database ORM)
- Cardano libraries
- And more...

### Step 3: Run Database Migrations

```bash
# Create database tables
npm run prisma:migrate

# Seed initial data (creates wallets and admin user)
npm run prisma:seed
```

**IMPORTANT**: After seeding, the service will generate wallet mnemonics if you didn't provide them. **Export and save these securely!**

### Step 4: Build the Admin Interface

```bash
cd frontend
npm install
npm run build
cd ..
```

### Step 5: Start the Service

```bash
# Production mode
npm run build && npm start

# OR Development mode (with auto-reload)
npm run dev
```

---

## ✅ Verification

### Check Service is Running

```bash
# Health check
curl -X GET 'http://localhost:3001/api/v1/health/' -H 'accept: application/json'

# Expected response:
# {"status":"success","data":{"status":"ok"}}
```

### Access Admin Dashboard

Open browser: http://localhost:3001/admin

Login with your `ADMIN_KEY` from `.env`

### Access API Documentation

Open browser: http://localhost:3001/docs

Interactive Swagger UI for all endpoints

---

## 🔑 Get Your Wallet Information

### Via API:

```bash
curl -X GET 'http://localhost:3001/api/v1/payment-source/' \
  -H 'accept: application/json' \
  -H 'token: your_admin_key_here'
```

Look for the response containing:
- `walletVkey` - Your seller wallet public key (needed for Cardano EIA `.env`)
- `walletAddress` - Where to send test ADA

### Via Admin Dashboard:

1. Go to http://localhost:3001/admin
2. Navigate to "Wallets" section
3. Find "Selling Wallet" for Preprod network
4. Copy the wallet address and vkey

---

## 💰 Fund Your Wallets

You need test ADA for the Preprod network:

**Option 1: Masumi Dispenser (Recommended)**
- URL: https://dispenser.masumi.network
- Paste your wallet address
- Request test ADA
- Wait 30-60 seconds

**Option 2: Cardano Faucet**
- URL: https://docs.cardano.org/cardano-testnets/tools/faucet
- Select "Preprod" network
- Paste wallet address
- Complete captcha

**Minimum funding:**
- Selling Wallet: 10 ADA (for fees and registration)
- Purchase Wallet: 20+ ADA (for testing payments)

---

## 🔗 Connect to Cardano EIA

After setup is complete, update your Cardano EIA `.env`:

```bash
cd /home/js/CascadeProjects/utils_Cardano_EIA/Cardano_EIA
nano .env
```

Add these values:

```ini
# Masumi Payment Service Configuration
PAYMENT_SERVICE_URL=http://localhost:3001/api/v1
PAYMENT_API_KEY=your_admin_key_from_masumi_env
NETWORK=Preprod

# Get these from Masumi payment-source endpoint or admin dashboard
SELLER_VKEY=addr_test1...  # From selling wallet
AGENT_IDENTIFIER=  # Leave empty until you register your agent
```

---

## 📊 Troubleshooting

### Issue: Database connection failed

**Solution:**
```bash
# Check PostgreSQL is running
docker ps  # if using Docker
# OR
sudo systemctl status postgresql  # if installed locally

# Test connection
psql postgresql://masumi:masumi_secure_pass@localhost:5432/masumi_payment
```

### Issue: Port 3001 already in use

**Solution:**
```bash
# Find what's using the port
lsof -i :3001

# Kill the process or change PORT in .env
PORT=3002
```

### Issue: npm install fails

**Solution:**
```bash
# Clear npm cache
npm cache clean --force

# Remove node_modules and reinstall
rm -rf node_modules package-lock.json
npm install
```

### Issue: Wallet generation fails

**Solution:**
- Make sure Blockfrost API key is correct
- Check you're using Preprod network API key
- Verify internet connection

---

## 🔄 Common Commands

```bash
# Start service
npm start

# Development mode (auto-reload)
npm run dev

# View logs
npm run dev  # logs to console

# Stop Docker PostgreSQL
docker stop masumi-postgres

# Start Docker PostgreSQL  
docker start masumi-postgres

# View database
docker exec -it masumi-postgres psql -U masumi -d masumi_payment

# Restart service
# Press Ctrl+C to stop, then npm start again
```

---

## 🚀 Next Steps

After Masumi Payment Service is running:

1. **Get wallet addresses** from admin dashboard
2. **Fund wallets** with test ADA
3. **Register your Cardano EIA agent** via API or admin
4. **Get agent identifier** and update Cardano EIA `.env`
5. **Test the integration** using the guides in Cardano_EIA folder

---

## 📚 Resources

- **Masumi Docs**: https://docs.masumi.network
- **Blockfrost Docs**: https://docs.blockfrost.io
- **Cardano Testnet Faucet**: https://docs.cardano.org/cardano-testnets/tools/faucet
- **Masumi Dispenser**: https://dispenser.masumi.network

---

## ⚠️ Security Notes

1. **NEVER commit `.env` file** - Contains sensitive keys
2. **Export wallet mnemonics** immediately after first seed
3. **Store mnemonics securely** - They control your funds
4. **Use strong ADMIN_KEY** - Minimum 15 characters
5. **Change ENCRYPTION_KEY** - Must be 32 characters
6. **Keep Blockfrost API key private** - Don't share publicly

---

**Setup prepared! Follow the steps above to get Masumi running! 🎉**

*Last Updated: November 8, 2025*
