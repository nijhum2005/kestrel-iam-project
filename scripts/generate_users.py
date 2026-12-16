import csv
import random
from collections import Counter
from datetime import date, timedelta

random.seed(2026)

FIRST = ["Aisha","Ben","Chloe","Dan","Elena","Farid","Grace","Hiro","Isla","Jamal",
         "Kavya","Liam","Maya","Noah","Olivia","Priya","Quinn","Rohan","Sofia","Tariq",
         "Uma","Victor","Wen","Xavier","Yasmin","Zane","Amelia","Bilal","Carmen","Dev",
         "Emma","Felix","Gabriel","Hannah","Ivan","Jia","Kofi","Layla","Mateo","Nina"]
LAST = ["Nguyen","Carter","Singh","Okafor","Martinez","Haddad","Kim","Tanaka","Brown","Williams",
        "Patel","Chen","Rossi","Ahmed","Johnson","Silva","Kowalski","Murphy","Hossain","Lopez",
        "Wilson","Das","Evans","Fraser","Gupta","Hughes","Ito","Jones","Khan","Lee",
        "Moore","Nair","Owens","Perera","Reid","Santos","Thompson","Usman","Walker","Young"]

STRUCTURE = [
    ("Sales", [("Sales Rep", 25), ("Sales Manager", 5)]),
    ("Operations", [("Warehouse Staff", 24), ("Ops Coordinator", 5), ("Ops Manager", 1)]),
    ("Finance", [("AP Clerk", 5), ("Finance Analyst", 6), ("Finance Manager", 3)]),
    ("IT", [("IT Helpdesk", 6), ("IT Admin", 3), ("IT Manager", 1)]),
    ("Customer Service", [("CS Agent", 8), ("CS Team Lead", 2)]),
    ("HR", [("HR Officer", 4), ("HR Manager", 2)]),
]

MANAGER_ROLE = {
    "Sales Rep": "Sales Manager",
    "Warehouse Staff": "Ops Coordinator",
    "Ops Coordinator": "Ops Manager",
    "AP Clerk": "Finance Manager",
    "Finance Analyst": "Finance Manager",
    "IT Helpdesk": "IT Manager",
    "IT Admin": "IT Manager",
    "CS Agent": "CS Team Lead",
    "HR Officer": "HR Manager",
}

PILOT = {"IT Manager": 1, "IT Admin": 2, "IT Helpdesk": 2,
         "Finance Manager": 1, "AP Clerk": 2, "Finance Analyst": 2}

pairs = random.sample([(f, l) for f in FIRST for l in LAST], 100)
pair_iter = iter(pairs)
start, end = date(2018, 1, 1), date(2026, 9, 30)
span = (end - start).days

people = []
n = 0
for dept, roles in STRUCTURE:
    for role, count in roles:
        for _ in range(count):
            n += 1
            first, last = next(pair_iter)
            hired = start + timedelta(days=random.randint(0, span))
            people.append({
                "UserID": f"K{n:03d}",
                "Name": f"{first} {last}",
                "Department": dept,
                "Role": role,
                "Manager": "",
                "Status": "Active",
                "Hire date": hired.strftime("%d/%m/%Y"),
                "Entra account": "",
                "Okta account": "",
                "MFA status": "Not registered",
                "Last activity": "",
                "Okta pilot": "N",
            })

by_role = {}
for p in people:
    by_role.setdefault(p["Role"], []).append(p)

counters = {}
for p in people:
    mrole = MANAGER_ROLE.get(p["Role"])
    if mrole:
        mgrs = by_role[mrole]
        i = counters.get(p["Role"], 0)
        p["Manager"] = mgrs[i % len(mgrs)]["Name"]
        counters[p["Role"]] = i + 1
    else:
        p["Manager"] = "Executive team"

pilot_left = dict(PILOT)
for p in people:
    if pilot_left.get(p["Role"], 0) > 0:
        p["Okta pilot"] = "Y"
        pilot_left[p["Role"]] -= 1

fields = ["UserID", "Name", "Department", "Role", "Manager", "Status", "Hire date",
          "Entra account", "Okta account", "MFA status", "Last activity", "Okta pilot"]
with open("hr_users.csv", "w", newline="", encoding="utf-8-sig") as f:
    writer = csv.DictWriter(f, fieldnames=fields)
    writer.writeheader()
    writer.writerows(people)

print("Total people:", len(people))
for dept, c in Counter(p["Department"] for p in people).items():
    print(f"  {dept}: {c}")
print("Okta pilot users:", sum(1 for p in people if p["Okta pilot"] == "Y"))
print("Saved hr_users.csv")