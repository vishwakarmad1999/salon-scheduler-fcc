#! /bin/bash

PSQL="psql -X -U freecodecamp -d salon -t -c"

MAIN_MENU() {
  SERVICES=$($PSQL "select service_id, name from services")

  echo "$SERVICES" | while read SERVICE_ID BAR NAME
  do
    echo "$SERVICE_ID) $NAME"
  done

  read SERVICE_ID_SELECTED

  SERVICE_NAME=$($PSQL "select name from services where service_id=$SERVICE_ID_SELECTED")
  if [[ -z $SERVICE_NAME ]]
  then
    echo "$SERVICES" | while read SERVICE_ID BAR NAME
    do
      echo "$SERVICE_ID) $NAME"
    done
    read SERVICE_ID_SELECTED
  fi

  echo -e "\nPlease enter your phone number:"
  read CUSTOMER_PHONE

  CUSTOMER_ID=$($PSQL "select customer_id from customers where phone='$CUSTOMER_PHONE'")
  if [[ -z $CUSTOMER_ID ]]
  then
    # read customer's name
    echo -e "\nPlease enter your name:"
    read CUSTOMER_NAME

    # insert a customer record 
    CUSTOMER_INSERT_RES=$($PSQL "insert into customers (phone, name) values ('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
    
    # fetch customer's id
    CUSTOMER_ID=$($PSQL "select customer_id from customers where phone='$CUSTOMER_PHONE'")
  fi

  echo -e "\nPlease enter the appointment time:"
  read SERVICE_TIME

  # insert record into appointments
  APPOINTMENT_INSERT_RES=$($PSQL "insert into appointments (customer_id, service_id, time) values ($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

  # fetch customer's name
  CUSTOMER_NAME=$($PSQL "select name from customers where customer_id=$CUSTOMER_ID")

  # display message
  echo -e "\nI have put you down for a$SERVICE_NAME at $SERVICE_TIME,$CUSTOMER_NAME."
}

MAIN_MENU
