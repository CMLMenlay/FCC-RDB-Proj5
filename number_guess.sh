#!/bin/bash

# PSQL variable for database connection
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Randomly generate a number between 1 and 1000
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

# Prompt for username
echo "Enter your username:"
read USERNAME

# Get user data
USER_DATA=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_DATA ]]
then
  # New user logic
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  # Add new user to DB
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
else
  # Returning user logic
  echo "$USER_DATA" | while IFS="|" read GAMES_PLAYED BEST_GAME
  do
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  done
fi

# Start the game
echo "Guess the secret number between 1 and 1000:"
GUESS_COUNT=0

while true
do
  read USER_GUESS

  # Check if input is an integer
  if [[ ! $USER_GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  else
    ((GUESS_COUNT++))
    
    if [[ $USER_GUESS -eq $SECRET_NUMBER ]]
    then
      # Victory message
      echo "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"
      break
    elif [[ $USER_GUESS -gt $SECRET_NUMBER ]]
    then
      echo "It's lower than that, guess again:"
    else
      echo "It's higher than that, guess again:"
    fi
  fi
done

# --- Post-game: Update Database ---
# Increment games played
UPDATE_GAMES=$($PSQL "UPDATE users SET games_played = games_played + 1 WHERE username='$USERNAME'")

# Get current best game
CURRENT_BEST=$($PSQL "SELECT best_game FROM users WHERE username='$USERNAME'")

# Update best_game if it's NULL or if current guesses are fewer
if [[ -z $CURRENT_BEST || $GUESS_COUNT -lt $CURRENT_BEST ]]
then
  UPDATE_BEST=$($PSQL "UPDATE users SET best_game = $GUESS_COUNT WHERE username='$USERNAME'")
fi