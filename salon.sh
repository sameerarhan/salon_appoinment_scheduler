#!/bin/bash
# This line tells the system that this script should be run using the Bash shell.
# Without it, the system may not know how to interpret the commands.

# -----------------------------
# Set up the PSQL command variable
# -----------------------------
PSQL="psql --username=freecodecamp --dbname=salon -h 127.0.0.1 -t -c"
# Explanation:
# - psql: the command-line client to interact with PostgreSQL.
# - --username=freecodecamp: we will log in as the 'freecodecamp' PostgreSQL user.
# - --dbname=salon: connect to the 'salon' database.
# - -h 127.0.0.1: connect via TCP to localhost, this ensures password auth (md5) is used.
# - -t: "tuples only" — removes headers and footers from query output, making parsing easier.
# - -c: allows executing a single command from the command line.

# -----------------------------
# Function to display all available salon services
# -----------------------------
DISPLAY_SERVICES() {
  echo -e "\nWelcome to the Salon. Here are our services:"
  # Run SQL query to fetch service_id and name from 'services' table, ordered by ID.
  # The output is piped to a while loop for formatting.
  $PSQL "SELECT service_id, name FROM services ORDER BY service_id;" | while read SERVICE_ID BAR NAME
  do
    # For each line returned by the query:
    # SERVICE_ID = the first field (e.g., 1)
    # BAR = the separator (usually '|', ignored)
    # NAME = the name of the service (e.g., Cut)
    echo "$SERVICE_ID) $NAME"
    # Prints in the format expected by the freeCodeCamp tests:
    # 1) Cut
  done
}

# -----------------------------
# Call the DISPLAY_SERVICES function
# -----------------------------
DISPLAY_SERVICES

# -----------------------------
# Read user's service selection
# -----------------------------
read SERVICE_ID_SELECTED
# The user inputs the number of the service they want.
# Example: "1" for Cut, "2" for Color.

# -----------------------------
# Validate the service selection
# -----------------------------
SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED;")
# Fetch the service name corresponding to the chosen ID.
# If the user entered an invalid ID, this variable will be empty.

# If the selection is invalid, repeat once (loop could be added for repeated attempts)
if [[ -z $SERVICE_NAME ]]
then
  echo "I could not find that service. Please select a valid service."
  DISPLAY_SERVICES
  read SERVICE_ID_SELECTED
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED;")
fi

# -----------------------------
# Ask for the customer's phone number
# -----------------------------
echo -e "\nEnter your phone number:"
read CUSTOMER_PHONE
# Phone number is used as a unique identifier for the customer.

# -----------------------------
# Check if the customer already exists in the database
# -----------------------------
CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE';")
# If the query returns nothing, the customer does not exist yet.

# -----------------------------
# Insert the customer if they don't exist
# -----------------------------
if [[ -z $CUSTOMER_NAME ]]
then
  echo "I don't have a record for that phone number. What is your name?"
  read CUSTOMER_NAME
  # Insert the new customer into the 'customers' table
  $PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME', '$CUSTOMER_PHONE');"
fi

# -----------------------------
# Retrieve the customer_id for appointments
# -----------------------------
CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE';")
# This ID is required to link the appointment to the customer.

# -----------------------------
# Ask for the appointment time
# -----------------------------
echo "Enter the time for your appointment:"
read SERVICE_TIME
# Example input: "6:00pm"

# -----------------------------
# Insert the appointment into the 'appointments' table
# -----------------------------
$PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME');"
# This creates a new appointment linked to the customer and the selected service.

# -----------------------------
# Confirmation message
# -----------------------------
echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
# Example output:
# I have put you down for a Color at 6:00pm, Saleem Basha.
