function features = ExtractFeatureMat(Z)
%EXTRACTFEATUREMAT Summary of this function goes here
%   Detailed explanation goes here

% 데이터 쪼개기
% split the signals with 2s ephoc => 2s = 1000 samples (500Hz * 2s)
time_window = 2;                   % 1 세그먼트가 몇초인지
Fs = 500;                          % 샘플링 레이트
ephoc = time_window * Fs;          % 에폭
num_features = 5;                  % 추출할 특징 개수

% n x 7 matrix
% mean, std, mean_abs_diff1, mean_abs_diff2, activity, mobility, complexity

for channel = 1:size(Z, 1)        % Z의 모든 채널(row)에 대하여 iterate
    signal = Z(channel, :);
    num_segment = size(signal, 2) / ephoc;

    % pre-allocate features matrix
    features = zeros(num_segment, num_features);

    for i = 1:num_segment
        start_idx = (i-1) * ephoc + 1;
        end_idx = start_idx + ephoc - 1;
        segment = signal(start_idx : end_idx);

        % extract features
        dsegment = diff(segment);

        % seg_mean = mean(segment);
        seg_std = std(segment);
        seg_mean_abs_diff1 = mean(dsegment);
        % seg_mean_abs_diff2 = mean(diff(dsegment));
        
        seg_activity = var(segment);
        seg_mobility = GetMobility(segment);
        seg_complexity = GetComplexity(segment);
       
        % seg_cwt = cwt(segment, "bump", Fs, FrequencyLimits = [0, 40]);
        % seg_cwt = abs(seg_cwt).^2;

        % form feature vector
        features(i, : ) = [seg_std, seg_mean_abs_diff1, seg_activity, seg_mobility, seg_complexity];
    end
end

end


    % @TODO: 리턴값에 맨 마지막 채널의 특징만 들어감. 원본 매트릭스 Z의 모든 채널의 피처를 저장하는 매트릭스를 리턴해야함

