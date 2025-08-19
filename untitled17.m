function low_pass_filter_design_with_ga()
    % Alçak geçiren filtre tasarımı ile genetik algoritma
    N = 11;  % Filtre katsayı sayısı (tek sayı olmalı)
    f_cutoff = pi/5;  % Kesme frekansı (normalleştirilmiş frekans olarak [0, 1])
    max_iterations = 500;  % Maksimum iterasyon sayısı
    population_size = 200;  % Başlangıç popülasyon büyüklüğü
    
    % Genetik algoritmanın ayarlarının tanımlanması
    options = optimoptions('ga', 'Display', 'iter', ...
                           'PopulationSize', population_size, ...
                           'MaxGenerations', max_iterations, ...
                           'PlotFcn', {@gaplotbestf});
    
    % Genetik algoritma ile en iyi filtre katsayılarını bul
    [optimal_coeffs] = ga(@(coeffs) fitness_function(coeffs, N, f_cutoff), ...
                           N, [], [], [], [], ...
                           zeros(N, 1), ones(N, 1), [], options);
    
    % Simetrik filtre katsayılarını oluştur
    optimal_coeffs = make_symmetric(optimal_coeffs);
    
    % Optimal katsayılar ekrana yazdırılır
    fprintf('Optimal Filtre Katsayıları:\n');
    disp(optimal_coeffs);  % Katsayıları ekrana yazdır

    % Optimal katsayıları kullanarak alçak geçiren filtreyi oluştur
    [h, f] = freqz(optimal_coeffs, 1, 1024);
    
    % Frekans tepkisini çiz
    figure;
    subplot(3, 1, 1);
    plot(f*100/(2*pi), abs(h)); % Y ekseninde |H(f)| değerleri %%%%%EEN MANTIKLI GÖSTERİM 
    title('Frekans Tepkisi');
    xlabel('Normalized Frequency (\times\pi rad/sample)');
    ylabel('Magnitude Response');
    grid on;

    subplot(3, 1, 2);
    plot(f/pi, angle(h)); % Faz tepkisi
    title('Faz Tepkisi');
    xlabel('Normalized Frequency (\times\pi rad/sample)');
    ylabel('Phase (radians)');
    grid on;

    subplot(3, 1, 3);
    plot(f/pi, 20 * log10(abs(h))); % Faz tepkisi
    title('Faz Tepkisi');
    xlabel('Normalized Frequency (\times\pi rad/sample)');
    ylabel('Phase (radians)');
    grid on;
end

function cost = fitness_function(coeffs, N, f_cutoff)
    % Fitness fonksiyonu
    % Katsayılar ile alçak geçiren filtreyi oluştur
    [h, f] = freqz(coeffs, 1, 1024);  % Frekans cevabını hesapla
   

    % Hedef: Kesme frekansındaki tepki 1 olmalı, diğerlerinde 0 olmalı
    magnitude_response = abs(h);  % Frekans cevabının mutlak değeri

    % Düşük geçiren filtre için hedef: kesme frekansında 1, diğerlerinde 0 olmalı
    desired_response = zeros(size(f));
    desired_response(f <= f_cutoff) = 1;  % Kesme frekansının altında

    % Uygunluk fonksiyonunu hesaplayalım
    cost = sum((magnitude_response - desired_response).^2); 
    % En düşük hata, en iyi çözüm anlamına gelir
end

function coeffs = make_symmetric(coeffs)
    % Katsayıların simetrik olmasını sağla
    mid_index = (length(coeffs) + 1) / 2; % Orta indeksi bul
    coeffs(mid_index + 1:end) = coeffs(mid_index - 1:-1:1); % Simetrik olarak ayarla
end