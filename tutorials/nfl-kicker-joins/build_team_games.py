"""Extract team-game opportunities from the complete 2025 NFL play-by-play file."""
import csv
import gzip
import sys
from collections import Counter
from datetime import date


def extract(plays, output):
    teams = {}
    seen = set()
    with gzip.open(plays, "rt", newline="", encoding="utf-8") as stream:
        for row in csv.DictReader(stream):
            if (row["season"], row["season_type"]) != ("2025", "REG"):
                continue
            game = row["game_id"]
            home, away = row["home_team"], row["away_team"]
            for team, opponent in ((home, away), (away, home)):
                key = game, team
                info = (date.fromisoformat(row["game_date"]).isoformat(), int(row["week"]), opponent)
                if key not in teams:
                    teams[key] = (info, Counter())
                if teams[key][0] != info:
                    raise ValueError(f"Inconsistent fixture {key}")
            if row["extra_point_attempt"] != "1":
                continue
            play = game, row["play_id"]
            result = row["extra_point_result"]
            if (play in seen or row["play_type"] != "extra_point" or
                    result not in ("good", "failed", "blocked") or row["play_deleted"] == "1"):
                raise ValueError(f"Ambiguous PAT {play}")
            seen.add(play)
            teams[game, row["posteam"]][1][result] += 1
    if len(teams) != 544 or len({game for game, team in teams}) != 272:
        raise ValueError("Unexpected 2025 schedule")
    with open(output, "w", newline="", encoding="utf-8") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(["game_id", "game_date", "week", "team", "opponent", "play_attempts", "play_made"])
        for (game, team), ((day, week, opponent), counts) in sorted(teams.items()):
            writer.writerow([game, day, week, team, opponent, sum(counts.values()), counts["good"]])


if __name__ == "__main__":
    extract(*sys.argv[1:])
