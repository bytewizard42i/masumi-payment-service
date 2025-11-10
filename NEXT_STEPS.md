# ✅ Masumi Payment Service - Setup Progress

## What's Done ✓

- [x] **Step 1**: PostgreSQL Docker container running
- [x] **Step 2**: Environment configured (.env file updated)
- [x] **Step 3**: NPM dependencies installed (1313 packages)
- [ ] **Step 4**: Database migrations & seeding (REQUIRES YOUR ACTION)

---

## 🔑 REQUIRED: Get Blockfrost API Key

Before proceeding, you MUST get a free Blockfrost API key:

### Get API Key (2 minutes):

1. **Visit**: https://blockfrost.io
2. **Sign up** (free account)
3. **Create Project**:
   - Click "Add Project"
   - Select **"Cardano Preprod"** network
   - Give it a name: "Cardano EIA"
4. **Copy API Key** from project dashboard

### Add to .env File:

```bash
nano .env

# Find this line and add your key:
BLOCKFROST_API_KEY_PREPROD="YOUR_KEY_HERE"

# Save: Ctrl+X, Y, Enter
```

---

## 🚀 Step 4: Complete Database Setup

After adding your Blockfrost API key:

```bash
cd /home/js/CascadeProjects/utils_Cardano_EIA/masumi-payment-service

# Run database migrations (creates tables)
npm run prisma:migrate

# Seed database (creates wallets and admin user)
npm run prisma:seed
```

**IMPORTANT**: The seed command will generate wallet mnemonics. **SAVE THESE IMMEDIATELY!**

---

## 💰 Step 5: Fund Your Wallets

After seeding completes:

### Get Wallet Addresses:

```bash
# Option 1: Via API
curl -X GET 'http://localhost:3001/api/v1/payment-source/' \
  -H 'token: CardanoEIA_Admin_Key_2025_Secure'

# Option 2: Via admin dashboard (after starting service)
# http://localhost:3001/admin
```

### Get Test ADA:

1. **Visit**: https://dispenser.masumi.network
2. **Paste your Selling Wallet address**
3. **Request test ADA**
4. **Wait 30-60 seconds**

You need at least **10 ADA** in the Selling Wallet for agent registration.

---

## 🎯 Step 6: Start the Service

### Build Admin Interface:

```bash
cd frontend
npm install
npm run build
cd ..
```

### Start Service:

```bash
# Production mode
npm run build && npm start

# OR Development mode (with auto-reload)
npm run dev
```

### Access:

- **Admin Dashboard**: http://localhost:3001/admin
- **API Docs**: http://localhost:3001/docs
- **Health Check**: http://localhost:3001/api/v1/health/

**Login**: Use `CardanoEIA_Admin_Key_2025_Secure`

---

## 📋 Quick Reference

### PostgreSQL (Already Running):
```bash
# Check status
docker ps | grep masumi-postgres

# View logs
docker logs masumi-postgres

# Stop
docker stop masumi-postgres

# Start
docker start masumi-postgres
```

### Masumi Service:
```bash
# Start service
npm start

# Development mode
npm run dev

# Check health
curl http://localhost:3001/api/v1/health/
```

---

## 🔗 After Service is Running

Update your Cardano EIA `.env`:

```bash
cd /home/js/CascadeProjects/utils_Cardano_EIA/Cardano_EIA
nano .env
```

Add:
```ini
# From Masumi setup
PAYMENT_SERVICE_URL=http://localhost:3001/api/v1
PAYMENT_API_KEY=CardanoEIA_Admin_Key_2025_Secure
NETWORK=Preprod

# Get from payment-source endpoint after funding wallets
SELLER_VKEY=addr_test1...  # From /api/v1/payment-source/
```

---

## ⚠️ Current Configuration

**Database**: `postgresql://masumi:masumi_secure_pass@localhost:5432/masumi_payment`  
**Admin Key**: `CardanoEIA_Admin_Key_2025_Secure`  
**Port**: `3001`  
**Network**: `Preprod` (testnet)

**⚠️ Missing**: BLOCKFROST_API_KEY_PREPROD (you need to add this!)

---

## 🐛 Troubleshooting

### "Blockfrost API key required"
- You haven't added your API key to `.env`
- Get one from https://blockfrost.io

### "Database connection failed"
```bash
# Check PostgreSQL is running
docker ps | grep masumi-postgres

# Restart if needed
docker restart masumi-postgres
```

### "Port 3001 already in use"
```bash
# Find what's using it
lsof -i :3001

# Change port in .env
PORT=3002
```

---

## 📚 Full Documentation

- `SETUP_INSTRUCTIONS.md` - Complete setup guide
- `MASUMI_SETUP_QUICKREF.md` - Quick reference (in parent folder)
- Masumi Docs: https://docs.masumi.network

---

## ✅ Checklist

- [x] PostgreSQL running
- [x] .env configured (except Blockfrost key)
- [x] Dependencies installed
- [ ] **👉 GET BLOCKFROST API KEY** ← DO THIS NEXT
- [ ] Run database migrations
- [ ] Run database seed
- [ ] Build frontend
- [ ] Start service
- [ ] Get wallet addresses
- [ ] Fund wallets
- [ ] Register Cardano EIA agent

---

**Next Action**: Get your Blockfrost API key and add it to `.env`!

Then run:
```bash
npm run prisma:migrate
npm run prisma:seed
```

🚀 You're almost there!
