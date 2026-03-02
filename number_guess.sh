#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

RANDOM_NUMBER=$(( $RANDOM % 1000 + 1 ))

echo "Enter your username:"
read USERNAME

CHECK=$($PSQL "SELECT username FROM guesses WHERE username='$USERNAME'")

if [[ -z $CHECK ]]
then
  #username is not registred in database
  echo -e "Welcome, $USERNAME! It looks like this is your first time here.\n"
  FETCH=$($PSQL "INSERT INTO guesses(username, games_played) VALUES('$USERNAME', 1)")
else
  #username is already registred
  GAMES_PLAYED=$($PSQL "SELECT games_played FROM guesses WHERE username='$USERNAME'")
  BEST_GAME=$($PSQL "SELECT best_game FROM guesses WHERE username='$USERNAME'")
  echo -e "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses.\n"
fi

INPUT_NUMBER=0
NUMBER_OF_GUESSES=0

echo "Guess the secret number between 1 and 1000:"

while (( $INPUT_NUMBER != $RANDOM_NUMBER ))
do
  read INPUT_NUMBER
  if [[ $INPUT_NUMBER =~ ^[0-9]+$ ]]
  then
    if (( $INPUT_NUMBER > $RANDOM_NUMBER ))
    then
      echo "It's lower than that, guess again:"
    elif (( $INPUT_NUMBER < $RANDOM_NUMBER ))
    then
      echo "It's higher than that, guess again:"
    fi
  else
    echo "That is not an integer, guess again:"
  fi
  ((NUMBER_OF_GUESSES++))
done

if [[ -z $CHECK ]]
then
  FETCH=$($PSQL "UPDATE guesses SET best_game = $NUMBER_OF_GUESSES WHERE username = '$USERNAME'")
else
  FETCH=$($PSQL "UPDATE guesses SET best_game = $NUMBER_OF_GUESSES WHERE best_game > $NUMBER_OF_GUESSES AND username = '$USERNAME'")
fi

echo -e "\nYou guessed it in $NUMBER_OF_GUESSES tries. The secret number was $RANDOM_NUMBER. Nice job!"
