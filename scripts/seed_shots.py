# Screenshot data for shots.yml: a week of sessions and one pattern of your own. Dates count from 2001, as Swift writes them.
import json, time, uuid, sys
now = time.time() - 978307200
names = ["Box", "4-7-8", "Relax", "Coherent", "Box", "Body scan", "Relax"]
records = [{"id": str(uuid.uuid4()).upper(), "date": now - d * 86400 - 3600, "pattern": n, "seconds": s}
           for d, n, s in zip([0, 1, 2, 3, 4, 6, 7], names, [180, 300, 180, 600, 180, 300, 60])]
custom = [{"id": str(uuid.uuid4()).upper(), "name": "Evening", "inhale": 4, "holdIn": 2, "exhale": 8, "holdOut": 0, "isCustom": True}]
json.dump({"custom": custom, "records": records}, open(sys.argv[1], "w"))
