# 📱 Expense Tracker App

You are an expert Flutter engineer.  
Build a **real-world, production-grade Expense Tracker mobile application in Flutter** with **NO authentication** and **NO machine learning**.

The app must be:

- Fully offline
- Use a **local database (Sqflite or Hive)**
- Follow **proper Clean Architecture (Presentation → Domain → Data layers)**
- Use **state management (Riverpod or Provider)**
- Add **all required dependencies in pubspec.yaml**
- Designed like a **Play Store quality finance app**

Do NOT use:

- Authentication
- AI / ML
- Bank API
- Cloud sync

---

## 🎯 CORE PURPOSE

The app allows users to:

- Track income and expenses
- Manage categories and wallets
- Set budgets
- View analytics
- Export reports

---

## 📦 REQUIRED MODULES

### 1. TRANSACTION MODULE

Each transaction must have:

- id
- amount
- type (income/expense)
- categoryId
- walletId
- date
- note
- isRecurring
- createdAt

Features:

- Add transaction
- Edit transaction
- Delete transaction
- List by date
- Filter by category
- Filter by wallet
- Monthly and daily views

UI:

- Floating Action Button to add
- Swipe to delete
- Tap to edit
- Validation for empty and negative values

---

### 2. CATEGORY MODULE

Preload categories:
Food, Transport, Rent, Utilities, Shopping, Entertainment, Salary, Freelance

Each category:

- id
- name
- icon
- color
- type (income/expense/both)
- isActive

Features:

- Add category
- Edit category
- Disable category
- Choose icon and color

No nested categories.

---

### 3. WALLET / ACCOUNT MODULE

Wallet types:
Cash, Bank, Card, Mobile Wallet

Each wallet:

- id
- name
- balance
- type

Features:

- Add wallet
- Edit wallet
- Delete wallet
- Transfer between wallets
- Auto update balance on transaction

---

### 4. BUDGET MODULE

User can:

- Set monthly budget per category
- Set overall monthly budget

Each budget:

- id
- categoryId
- limitAmount
- month
- year

Features:

- Budget progress bar
- Red warning when exceeded
- Budget summary screen

---

### 5. ANALYTICS MODULE

Charts:

- Pie chart → category-wise spending
- Line chart → monthly trend
- Bar chart → daily expenses

Filters:

- Date range
- Wallet
- Category

Use chart package like **fl_chart**.

---

### 6. EXPORT MODULE

Export:

- PDF
- CSV

Export options:

- Date range
- Category-wise

---

### 7. SETTINGS MODULE

Include:

- Currency selector
- Start week (Mon/Sun)
- Light/Dark theme
- Backup to local file
- Restore from file
- Reset all data

---

## 🗄 DATABASE STRUCTURE

Tables:

Transaction:
id, amount, type, categoryId, walletId, date, note, isRecurring, createdAt

Category:
id, name, icon, color, type, isActive

Wallet:
id, name, balance, type

Budget:
id, categoryId, limitAmount, month, year

---

## 🏗 CLEAN ARCHITECTURE (MANDATORY)

Use this folder structure exactly:
