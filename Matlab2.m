clc;
clear;

%% Data acquisition

duration = 600;

time = 0:duration-1;
voltage = zeros(1, duration);
temperature = zeros(1, duration);

V0 = 0.5;     % Voltage at 0°C
TC = 0.01;    % 10 mV/°C

% Connect to Arduino
a = arduino();

for i = 1:duration
    
    % Read voltage from analog pin A0
    voltage(i) = readVoltage(a, 'A0');
    
    % Convert to temperature
    temperature(i) = (voltage(i) - V0) / TC;
    
    pause(1); % wait 1 second
    
end

% Statistics
minTemp = min(temperature);
maxTemp = max(temperature);
avgTemp = mean(temperature);

%% Plot

figure;
plot(time, temperature)
xlabel('Time (s)')
ylabel('Temperature (°C)')
title('Temperature vs Time')
grid on

saveas(gcf, 'temperature_plot.png')

%% Display formatted output

dateStr = datestr(now, 'dd/mm/yyyy');
location = 'Hull';

fprintf('Capsule Temperature Log\n');
fprintf('Date: %s\n', dateStr);

fprintf('Minute\tTemperature (°C)\n');
fprintf('--------------------------\n');

for i = 1:10
    minute = i - 1;
    temp = temperature(i*60);
    
    fprintf('%d\t%.2f\n', minute, temp);
end

fprintf('\n');
fprintf('Minimum Temperature: %.2f °C\n', minTemp);
fprintf('Maximum Temperature: %.2f °C\n', maxTemp);
fprintf('Average Temperature: %.2f °C\n', avgTemp);

%% Write to file

fileID = fopen('capsule_temperature.txt', 'w');

fprintf(fileID, 'Capsule Temperature Log\n');
fprintf(fileID, 'Date: %s\n', dateStr);

fprintf(fileID, 'Minute\tTemperature (°C)\n');
fprintf(fileID, '--------------------------\n');

for i = 1:10
    minute = i - 1;
    temp = temperature(i*60);
    
    fprintf(fileID, '%d\t%.2f\n', minute, temp);
end

fprintf(fileID, '\n');
fprintf(fileID, 'Minimum Temperature: %.2f °C\n', minTemp);
fprintf(fileID, 'Maximum Temperature: %.2f °C\n', maxTemp);
fprintf(fileID, 'Average Temperature: %.2f °C\n', avgTemp);

fclose(fileID);