clear;
terminate(pyenv)
pyenv('Version', 'C:\Users\classe mobile\miniconda3\envs\FLIR\python', 'ExecutionMode', 'OutOfProcess')

pyrunfile('Deactivate.py')

% Connexion à la caméra
IP_Cam = gigecamlist;
vid = gigecam(string(IP_Cam.IPAddress), 'PixelFormat', 'Mono16');
%vid.PreviewFullBitDepth = 'on';

%% Initialisation des tableaux
temperature = [];   % en °C (entrée manuelle ou automatique si connecté)
grayLevel = [];     % niveau de gris moyen

% Boucle sur les différentes températures
disp('Démarrage de la calibration thermique...');
for i = 1:10  % changer 5 selon le nombre de températures

    % === Étape manuelle ===
    % Entrer la température lue sur le thermomètre
    T = input('Entrer la température mesurée (en °C) : ');

    % Acquisition de l'image
    IR = snapshot(vid);

    imshow(IR);
    title(['Température = ', num2str(T), ' °C']);

    % Définir manuellement une ROI (zone sur la plaque)
    roi = drawrectangle();  % sélection avec la souris
    mask = createMask(roi);
    meanGray = mean(IR(mask));

    % Affichage et enregistrement
    fprintf('Niveau de gris moyen : %.2f\n', meanGray);

    % Stockage
    temperature(end+1) = T;
    grayLevel(end+1) = meanGray;

    % Sauvegarde image
    imwrite(IR, ['calib_T' num2str(T) '.png']);
end

% Nettoyage
clear vid;

% === Affichage de la courbe de calibration ===
figure;
plot(grayLevel, temperature, 'o-', 'LineWidth', 2);
xlabel('Niveau de gris moyen');
ylabel('Température (°C)');
title('Courbe de calibration thermique de la caméra IR');
grid on;

% Optionnel : Ajustement linéaire
p = polyfit(grayLevel, temperature, 1);  % Ajustement linéaire
hold on;
xfit = linspace(min(grayLevel), max(grayLevel), 100);
yfit = polyval(p, xfit);
plot(xfit, yfit, '--r');
legend('Données mesurées', sprintf('Fit linéaire: T = %.2f*G + %.2f', p(1), p(2)));

terminate(pyenv)