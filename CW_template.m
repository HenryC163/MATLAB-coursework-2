% CW_template.m
a = arduino('COM3','Uno');  % Connect Arduino
greenPin = 'D2';
yellowPin = 'D3';
redPin = 'D4';
tempPin = 'A0';

% Call Task 2 function (LED temperature monitor)
temp_monitor(a, tempPin, greenPin, yellowPin, redPin);