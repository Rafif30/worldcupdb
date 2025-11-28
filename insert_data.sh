#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
echo "$($PSQL "TRUNCATE TABLE games, teams RESTART IDENTITY;")"

cat games.csv | while IFS=',' read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  # echo "$YEAR $ROUND $WINNER $OPPONENT $WINNER_GOALS $OPPONENT_GOALS"
  if [[ $WINNER != winner ]]
    then
    # get team id
    TEAMID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER';")

    # if not found team id
    if [[ -z $TEAMID ]]
      then
      INSERT_TEAM_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$WINNER');")

      if [[ $INSERT_TEAM_RESULT == 'INSERT 0 1' ]]
        then
        echo "Inserted into teams, $WINNER"
      fi
    fi
    OPPONENTID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT';")
    if [[ -z $OPPONENTID ]]
      then
      INSERT_OPPONENT_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$OPPONENT');")

      if [[ $INSERT_OPPONENT_RESULT == 'INSERT 0 1' ]]
        then
        echo "Inserted into teams, $OPPONENT"
      fi
    fi
  fi
done

cat games.csv | while IFS=',' read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  if [[ $WINNER != winner ]]
    then
    WINNERID=$($PSQL "SELECT team_id FROM teams WHERE name='$WINNER';")
    OPPONENTID=$($PSQL "SELECT team_id FROM teams WHERE name='$OPPONENT';")
    GAMEID=$($PSQL "SELECT game_id FROM games WHERE year=$YEAR AND round='$ROUND' AND winner_id='$WINNERID' AND opponent_id='$OPPONENTID';")
    if [[ -z $GAMEID ]]
      then
      INSERT_GAME_RESULT=$($PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $WINNERID, $OPPONENTID, $WINNER_GOALS, $OPPONENT_GOALS);")
      if [[ $INSERT_GAME_RESULT == 'INSERT 0 1' ]]
        then
        echo "Inserted into games, $YEAR $ROUND $WINNER $OPPONENT $WINNER_GOALS $OPPONENT_GOALS"
      fi
    fi
  fi
done