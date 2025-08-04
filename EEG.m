
% time domain features (완료)
% mean = [];
% std = [];
% mean_abs_diff1 = [];
% mean_abs_diff2 = [];
% 
% activity = [];
% mobility = [];
% complexity = [];


% @ TODO
% frequency domain features
% time-frequency domain features

% 원본 시그널 매트릭스

% Z = ExtractChannelFromTT(tt);                           % 모든 채널 추출
% Z = ExtractChannelFromTT(tt, channel_num);              % channel_num 번째 채널(col) 추출


% Initialize 2채널 EEG Matrix Z with Fp1 and Fp2 channel.
% Dimension of Z is 2 x (# of samples)
% 1 == 안정상태 / 2 == 집중상태
Z_13_1 = cell2mat(ExtractChannelFromTT(tt13_1, 1))';               % extract Fp1_subject00_1 from tt00_1  
Z_13_2 = [Fp1_13_2'];


% overlap 사용해서 1초 간격으로 겹치게 신호를 쪼갤수도 있음. 참고할 것
features_13_1 = ExtractFeatureMat(Z_13_1);
features_13_2 = ExtractFeatureMat(Z_13_2);

label_1 = zeros(size(features_13_1, 1), 1);            % 안정상태 라벨
label_2 = ones(size(features_13_2, 1), 1);             % 집중상태 라벨

data_13_1 = [features_13_1, label_1];                  % 안정상태 특징 (라벨 포함)
data_13_2 = [features_13_2, label_2];                  % 집중상태 특징 (라벨 포함)
dataset_13 = [data_13_1; data_13_2];


X = dataset_13( : , 1:end-1);                          % X = 특징 행렬
y = dataset_13( :, end);                               % Y = 레이블(정답)

% X 정규화
X_normalized = (X - mean(X)) ./ std(X);


% 데이터 분할 (훈련 데이터와 테스트 데이터)
cv = cvpartition(size(X, 1), 'HoldOut', 0.2); % 20%를 테스트 데이터로
X_train = X_normalized(training(cv), :);
y_train = y(training(cv));
X_test = X_normalized(test(cv), :);
y_test = y(test(cv));

% SVM 모델 학습
model = fitcsvm(X_train, y_train, 'KernelFunction', 'rbf');

% 모델 성능 평가
y_pred = predict(model, X_test);
accuracy = sum(y_pred == y_test) / length(y_test) * 100;
disp(['Test Accuracy: ', num2str(accuracy), '%']);

% 혼동 행렬
confusionchart(y_test, y_pred);

% 추가 성능 지표 (정확도, 정밀도, 재현율 등)
precision = sum((y_pred == 1) & (y_test == 1)) / sum(y_pred == 1);
recall = sum((y_pred == 1) & (y_test == 1)) / sum(y_test == 1);
f1_score = 2 * (precision * recall) / (precision + recall);
disp(['Precision: ', num2str(precision)]);
disp(['Recall: ', num2str(recall)]);
disp(['F1-Score: ', num2str(f1_score)]);
disp('================================================');

% 검증 데이터 만들기
Z_27_1 = [Fp1_27_1']; 
Z_27_2 = [Fp1_27_2'];

features_27_1 = ExtractFeatureMat(Z_27_1);
features_27_2 = ExtractFeatureMat(Z_27_2);

X_validation = [features_27_1; features_27_2];
y_validation = [label_1; label_2];

X_val_normalized = (X_validation - mean(X_validation)) ./ std(X_validation);

% 검증데이터로 모델 성능 평가
y_val_pred = predict(model, X_val_normalized);
accuracy = sum(y_val_pred == y_validation) / length(y_validation) * 100;
disp(['Test Accuracy w/ validation data: ', num2str(accuracy), '%']);

% 검증데이터 혼동 행렬
confusionchart(y_validation, y_val_pred);

% 검증데이터 추가 성능 지표 (정확도, 정밀도, 재현율 등)
precision = sum((y_val_pred == 1) & (y_validation == 1)) / sum(y_val_pred == 1);
recall = sum((y_val_pred == 1) & (y_validation == 1)) / sum(y_validation == 1);
f1_score = 2 * (precision * recall) / (precision + recall);
disp(['Precision: ', num2str(precision)]);
disp(['Recall: ', num2str(recall)]);
disp(['F1-Score: ', num2str(f1_score)]);
disp('================================================');
