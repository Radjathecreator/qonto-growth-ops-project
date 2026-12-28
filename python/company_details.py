# COMPANY DETAILS: add information about a company, to help Sales
# API used: the free French company search (no password, no key)

import requests

url = "https://recherche-entreprises.api.gouv.fr/search"

# What to search: a name and a city is more precise than a name alone
searches = [
    "Le Petit Fleuriste Bordeaux",   # one company found
    "Le Petit Fleuriste",            # many companies with this name
    "zzqx company that is not real",  # nothing found
]

# The API gives codes, so I translate the ones I need
team_sizes = {"01": "1 to 2 people", "02": "3 to 5 people", "03": "6 to 9 people"}
activities = {"47.76Z": "Florist"}

for search in searches:
    # 1. Ask the API about this company
    answer = requests.get(url, params={"q": search}, timeout=10)
    answer.raise_for_status()        # stop here if the API has a problem
    data = answer.json()
    total = data["total_results"]

    # 2. Keep the result only if there is exactly one company
    print("Search:", search)
    if total == 0:
        print("  Not found")
    elif total > 1:
        print("  To check:", total, "companies found, add a city")
    else:
        company = data["results"][0]
        size = company["tranche_effectif_salarie"]
        activity = company["activite_principale"]

        # 3. Show the details that help Sales
        print("  Name:      ", company["nom_complet"])
        print("  Business:  ", activities.get(activity, activity))
        print("  City:      ", company["siege"]["libelle_commune"])
        print("  Team:      ", team_sizes.get(size, "other size"))
        print("  Locations: ", company["nombre_etablissements_ouverts"])
        print("  Open since:", company["date_creation"][:4])
    print()
