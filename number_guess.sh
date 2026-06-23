#!/bin/bash
GENERATED_NUMBER=$((1 + $RANDOM % 1000))
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
GUESSED="false"
TRIES=0

echo Enter your username:
read USERNAME
#check if user already exists
USER=$($PSQL "SELECT username FROM users WHERE username = '$USERNAME';")
if [[ -z $USER ]]
then
  echo -e "\nWelcome, $USERNAME! It looks like this is your first time here."
  INSERT_USER=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
else
  GAMES_PLAYED=$($PSQL "SELECT COUNT(game_id) FROM games WHERE username = '$USERNAME';")
  BEST_GAME=$($PSQL "SELECT MIN(tries) FROM games WHERE username = '$USERNAME';")
  echo -e "\nWelcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

echo -e "\nGuess the secret number between 1 and 1000:"
read USER_GUESS
while [[ $GUESSED == "false" ]]
do
  if ! [[ $USER_GUESS =~ ^[0-9]*$ ]]
  then
    echo -e "\nThat is not an integer, guess again:"
    ((++TRIES))
    read USER_GUESS
  elif [[ $USER_GUESS > $GENERATED_NUMBER ]]
  then
    echo -e "\nIt's lower than that, guess again:"
    ((++TRIES))
    read USER_GUESS
  elif [[ $USER_GUESS < $GENERATED_NUMBER ]]
  then
    echo -e "\nIt's higher than that, guess again:"
    ((++TRIES))
    read USER_GUESS
  elif [[ $USER_GUESS == $GENERATED_NUMBER ]]
  then
    ((++TRIES))
    echo -e "\nYou guessed it in $TRIES tries. The secret number was $GENERATED_NUMBER. Nice job!"
    WRITE_TO_DB=$($PSQL "INSERT INTO games(username, tries) VALUES('$USERNAME', $TRIES);")
    GUESSED="true"
  fi
done