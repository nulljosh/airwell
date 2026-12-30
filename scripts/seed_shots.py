# Screenshot data for shots.yml: a week of sessions and one pattern of your own. Dates count from 2001, as Swift writes them.
import datetime, json, sys, uuid
today = datetime.date.today()
def at(days, hour, minute):
    return datetime.datetime.combine(today - datetime.timedelta(days=days), datetime.time(hour, minute)).timestamp() - 978307200
sessions = [(0, 8, 12, "Box", 180), (1, 21, 5, "4-7-8", 300), (2, 20, 40, "Relax", 180), (3, 7, 55, "Coherent", 600),
            (4, 21, 30, "Box", 180), (6, 20, 10, "Body scan", 300), (7, 8, 30, "Relax", 60)]
records = [{"id": str(uuid.uuid4()).upper(), "date": at(d, h, m), "pattern": n, "seconds": s} for d, h, m, n, s in sessions]
custom = [{"id": str(uuid.uuid4()).upper(), "name": "Evening", "inhale": 4, "holdIn": 2, "exhale": 8, "holdOut": 0, "isCustom": True}]
json.dump({"custom": custom, "records": records}, open(sys.argv[1], "w"))
