#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"


# Insertar servicios si no existen
SERVICES_EXIST=$($PSQL "SELECT COUNT(*) FROM services;")
if [[ $SERVICES_EXIST -eq 0 ]]
then
  $PSQL "INSERT INTO services(name) VALUES('cut'),('color'),('perm');"
fi

# Función para mostrar menú de servicios
SHOW_SERVICES() {
  echo
  echo "~~~~~ MY SALON ~~~~~"
  echo
  echo "Welcome to My Salon, how can I help you?"
  echo

  # Listar servicios
  $PSQL "SELECT service_id, name FROM services ORDER BY service_id;" | while IFS="|" read SERVICE_ID NAME
do
  echo "$SERVICE_ID) $NAME"
done
  echo
}

# Función principal
MAIN_MENU() {
  SHOW_SERVICES
  # Leer service_id
read SERVICE_ID_SELECTED

# Obtener nombre del servicio
SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED;" | xargs)

# Validar servicio
if [[ -z $SERVICE_NAME ]]
then
  echo "I could not find that service. Please select again."
  MAIN_MENU
  return
fi

# Pedir teléfono
echo "What's your phone number?"
read CUSTOMER_PHONE

# Buscar cliente
CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE';" | xargs)

# Si no existe, pedir nombre e insertar
if [[ -z $CUSTOMER_NAME ]]
then
  echo "What's your name?"
  read CUSTOMER_NAME

  INSERT_CUSTOMER=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME');")
fi

# Pedir hora
echo "What time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
read SERVICE_TIME

# Obtener customer_id
CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE';")

# Insertar cita
INSERT_APPOINTMENT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME');")

# Mensaje final
echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
}

# Ejecutar menú principal
MAIN_MENU