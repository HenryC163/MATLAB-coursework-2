function temp_prediction(a, tempPin, greenPin, yellowPin, redPin)
% TEMP_PREDICTION continuously monitors a thermistor to track capsule temperature.
% It calculates the short-term rate of temperature change in °C/s and predicts
% the expected temperature in 5 minutes if the trend continues. The function 
% also updates LEDs to indicate stability: green for stable, red for rapid 
% increase (>+4°C/min), and yellow for rapid decrease (<-4°C/min). Smoothing 
% over recent readings reduces noise spikes, and output is printed to the screen 
% for real-time monitoring.

%% Initialization
t = [];
temp = [];
startTime = tic;  % track elapsed time

% Turn all LEDs off initially
writeDigitalPin(a, greenPin, 0);
writeDigitalPin(a, yellowPin, 0);
writeDigitalPin(a, redPin, 0);

% MCP9700A constants
V0 = 0.5;    % 0 °C voltage (V)
TC = 0.01;   % 10 mV/°C

%% Continuous monitoring loop
while true
    % --- Read temperature ---
    voltage = readVoltage(a, tempPin);
    tempCurrent = (voltage - V0) / TC;
    
    % --- Store data ---
    t(end+1) = toc(startTime);
    temp(end+1) = tempCurrent;
    
    % --- Smooth temperature derivative ---
    if length(temp) > 5
        dt = t(end) - t(end-5);  % time over last 5 readings
        dT = temp(end) - temp(end-5);
        rate = dT / dt;  % °C/s
    else
        rate = 0;
    end
    
    % Convert rate to °C/min
    rate_per_min = rate * 60;
    
    % --- Predict temperature in 5 minutes ---
    T_future = tempCurrent + rate * 300;  % 300 s = 5 min
    
    % --- Print info ---
    fprintf('Current: %.2f°C | Rate: %.2f °C/min | Predicted (5 min): %.2f°C\n', ...
        tempCurrent, rate_per_min, T_future);
    
    % --- LED logic ---
    if rate_per_min > 4
        writeDigitalPin(a, redPin, 1);
        writeDigitalPin(a, yellowPin, 0);
        writeDigitalPin(a, greenPin, 0);
    elseif rate_per_min < -4
        writeDigitalPin(a, yellowPin, 1);
        writeDigitalPin(a, redPin, 0);
        writeDigitalPin(a, greenPin, 0);
    else
        writeDigitalPin(a, greenPin, 1);
        writeDigitalPin(a, redPin, 0);
        writeDigitalPin(a, yellowPin, 0);
    end
    
    pause(1);  % 1-second loop
end
end