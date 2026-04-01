function temp_monitor(a, tempPin, greenPin, yellowPin, redPin)
% TEMP_MONITOR Monitors temperature and controls LEDs in real-time.
% - Arduino UNO
% - MCP9700A thermistor on tempPin (A0)
% - Red, Yellow, Green LEDs on digital pins with 220 Ω resistors

% Initialization
t = [];
temp = [];
startTime = tic;  % track elapsed time

% LEDs are off initially
writeDigitalPin(a, greenPin, 0);
writeDigitalPin(a, yellowPin, 0);
writeDigitalPin(a, redPin, 0);

% Blink control variables
yellowState = 0;
redState = 0;
yellowTimer = 0;
redTimer = 0;

% MCP9700A constants
V0 = 0.5;    % 0 °C voltage (V)
TC = 0.01;   % voltage per °C (V/°C)

% Continuous monitoring loop
while true
    % --- Read temperature ---
    voltage = readVoltage(a, tempPin);
    tempCurrent = (voltage - V0) / TC;
    
    % --- Store data for plotting ---
    t(end+1) = toc(startTime);
    temp(end+1) = tempCurrent;
    
    % --- Live temperature plot ---
    plot(t, temp, 'b-o'); 
    xlabel('Time (s)');
    ylabel('Temperature (°C)');
    xlim([max(0,t(end)-60) t(end)]); % show last 60s
    ylim([min(temp)-1, max(temp)+1]);
    drawnow;
    
    % --- LED control ---
    if tempCurrent < 18
        % Blink yellow LED at 0.5 s
        if toc(startTime) - yellowTimer >= 0.5
            yellowState = ~yellowState;
            writeDigitalPin(a, yellowPin, yellowState);
            yellowTimer = toc(startTime);
        end
        writeDigitalPin(a, greenPin, 0);
        writeDigitalPin(a, redPin, 0);
        
    elseif tempCurrent > 24
        % Blink red LED at 0.25 s
        if toc(startTime) - redTimer >= 0.25
            redState = ~redState;
            writeDigitalPin(a, redPin, redState);
            redTimer = toc(startTime);
        end
        writeDigitalPin(a, greenPin, 0);
        writeDigitalPin(a, yellowPin, 0);
        
    else
        % Green LED ON constant
        writeDigitalPin(a, greenPin, 1);
        writeDigitalPin(a, yellowPin, 0);
        writeDigitalPin(a, redPin, 0);
    end
    
    pause(0.05);  % small delay for timing stability
end
end