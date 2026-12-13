"""Synthetic retail banking data. Python standard library only."""
import csv, json, os, random
from datetime import datetime, timedelta

random.seed(42)
OUT = "data"
os.makedirs(OUT, exist_ok=True)
START, END = datetime(2026, 1, 1), datetime(2026, 11, 30)
CITIES = ["Pune", "Mumbai", "Delhi", "Bengaluru", "Chennai", "Hyderabad", "Kolkata", "Ahmedabad"]

def when(a=START, b=END):
    return a + timedelta(seconds=random.randint(0, int((b - a).total_seconds())))

def ts(d):
    return d.strftime("%Y-%m-%d %H:%M:%S")

def save(name, rows):
    with open(f"{OUT}/{name}.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)
    print(name, len(rows))

branches = [dict(branch_id=i, branch_name=f"{c} Main", city=c, last_updated=ts(START))
            for i, c in enumerate(CITIES, 1)]

first = ["Aarav", "Priya", "Rohan", "Sneha", "Imran", "Anita", "Vikram", "Meera", "John", "Kavya"]
last = ["Sharma", "Patil", "Iyer", "Khan", "Das", "Reddy", "Mehta", "Joshi"]
customers = []
for i in range(1, 2001):
    f, l = random.choice(first), random.choice(last)
    customers.append(dict(customer_id=i, full_name=f"{f} {l}", email=f"{f}.{l}{i}@example.com".lower(),
        phone=f"90000{i:05d}", city=random.choice(CITIES),
        segment=random.choice(["Retail", "Retail", "Retail", "Premium"]), last_updated=ts(when())))

accounts = [dict(account_id=i, customer_id=random.randint(1, 2000), branch_id=random.randint(1, 8),
    account_type=random.choice(["Savings", "Current"]), balance=round(random.uniform(1000, 500000), 2),
    status=random.choice(["Active"] * 19 + ["Closed"]), last_updated=ts(when())) for i in range(1, 3001)]

# Only a token and last 4 digits: no full card number, no CVV
cards = [dict(card_id=i, account_id=i, card_token=f"tok_{random.getrandbits(48):012x}",
    last4=f"{random.randint(0, 9999):04d}", card_type=random.choice(["Debit", "Credit"]),
    last_updated=ts(when())) for i in range(1, 2501)]

loans = [dict(loan_id=i, customer_id=random.randint(1, 2000),
    loan_type=random.choice(["Home", "Car", "Personal"]), principal=random.randrange(50000, 3000000, 5000),
    days_past_due=random.choice([0] * 17 + [15, 45, 100]), last_updated=ts(when())) for i in range(1, 801)]

categories = ["Grocery", "Fuel", "Travel", "Electronics", "Dining", "Utilities"]
merchants = [dict(merchant_id=i, merchant_name=f"Merchant {i}", category=random.choice(categories),
    city=random.choice(CITIES)) for i in range(1, 301)]

txns = []
for i in range(1, 100001):
    m = random.choice(merchants)
    txns.append(dict(txn_id=i, card_id=random.randint(1, 2500), merchant_id=m["merchant_id"],
        amount=round(min(random.lognormvariate(6.8, 1.0), 90000), 2), currency="INR",
        txn_time=ts(when()), city=m["city"], status=random.choice(["Approved"] * 24 + ["Declined"])))
# Injected problems for quality checks and fraud rules
for t in random.sample(txns, 300): t["amount"] = ""
for t in random.sample(txns, 200): t["amount"] = -abs(random.randint(1, 500))
for t in random.sample(txns, 150): t["card_id"] = 99999
for t in random.sample(txns, 100): t["amount"] = random.randint(150000, 400000)
txns += [dict(t) for t in random.sample(txns, 500)]  # duplicates

for name, rows in [("branches", branches), ("customers", customers), ("accounts", accounts),
                   ("cards", cards), ("loans", loans), ("merchants", merchants), ("transactions", txns)]:
    save(name, rows)

# Settlement file (JSON lines) for file-based ingestion
with open(f"{OUT}/settlements.json", "w") as f:
    for i, t in enumerate(random.sample(txns, 5000), 1):
        f.write(json.dumps(dict(settlement_id=i, txn_id=t["txn_id"], settled_amount=t["amount"] or None)) + "\n")
