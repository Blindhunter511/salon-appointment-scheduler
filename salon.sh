#!/bin/bash
PSQL="psql -X --username=freecodecamp --dbname=salon --tuples-only -c"
echo -e "\n~~ MY SALON ~~\n"
MAIN_MENU(){
  if [[ -n "$1" ]]
  then
    echo "$1"
  else 

    echo -e "\nWelcome to my salon, How can I help you\n"
  fi
  SERVICES=$($PSQL "SELECT service_id , name FROM services ORDER BY service_id")

  echo "$SERVICES" | while IFS=" |" read SERVICE_ID NAME
  do
    echo "$SERVICE_ID) $NAME"
  done
}
INPUT_FROM_USER(){
  while true
  do
    echo -e "\nWhat service do you want"
    read SERVICE_ID_SELECTED
    if [[ $SERVICE_ID_SELECTED =~ ^[0-9]+$ ]]
    then 
      SERVICE_ID_RESULT=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")
      SERVICE_NAME="$SERVICE_ID_RESULT"
      if [[ -z $SERVICE_ID_RESULT ]]
      then
        MAIN_MENU "I could not find that service . what would you like to do today"
      else
        echo -e "\nWhat's your phone number"
        read CUSTOMER_PHONE
        CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
        if [[ -z $CUSTOMER_ID ]]
        then
          echo -e "\nI don't have a record for that number, what's your name"
          read CUSTOMER_NAME
          INSERT_CUSTOMER=$($PSQL "INSERT INTO customers(phone,name) VALUES('$CUSTOMER_PHONE','$CUSTOMER_NAME')")
          CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
          echo -e "\nWhat time would you like your '$SERVICE_NAME', '$CUSTOMER_NAME'?"
          read SERVICE_TIME
        else
          CUSTOMER_PHONE_RESULT=$($PSQL "SELECT name from customers WHERE phone='$CUSTOMER_PHONE'")
          CUSTOMER_NAME="$CUSTOMER_PHONE_RESULT"
          echo -e "\nWhat time would you like your '$SERVICE_NAME', '$CUSTOMER_NAME'?"
          read SERVICE_TIME

        fi
        INSERT_APPOINTMENT=$($PSQL "INSERT INTO appointments(customer_id,service_id,time) VALUES($CUSTOMER_ID,$SERVICE_ID_SELECTED,'$SERVICE_TIME')")
        echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME." 
        break
      fi
    else 
      MAIN_MENU "Please enter numbers only"2
    fi

  done
}

MAIN_MENU
INPUT_FROM_USER
