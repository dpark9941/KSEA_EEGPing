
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

tt_intense_subjects_1 = {tt03_1, tt13_1, tt17_1, tt23_1, tt25_1, tt27_1, tt28_1, tt34_1};
tt_intense_subjects_2 = {tt03_2, tt13_2, tt17_2, tt23_2, tt25_2, tt27_2, tt28_2, tt34_2};

sampling_rate = 500;
% duration_relax = 180;
% duration_focused = 60;

% Initialize 2채널 EEG Matrix Z with Fp1 and Fp2 channel.
% Dimension of Z is 2 x (# of samples)
% 1 == 안정상태 / 2 == 집중상태
% extract Fp1_subject00_1 from tt00_1

% pre-allocate features matrix
num_rows = length(tt_intense_subjects_1);
num_cols_1 = size(tt_intense_subjects_1{1},1) * sampling_rate;
num_cols_2 = size(tt_intense_subjects_2{1},1) * sampling_rate;


raw_intense_subjects_1 = zeros(num_rows, num_cols_1);
raw_intense_subjects_2 = zeros(num_rows, num_cols_2);

for i = 1:length(tt_intense_subjects_1)
    % ith row of raw_1 will be subject i's Fp1 channel data
    raw_intense_subjects_1(i, :) = cell2mat(ExtractChannelFromTT(tt_intense_subjects_1{i}, 1))';
    raw_intense_subjects_2(i, :) = cell2mat(ExtractChannelFromTT(tt_intense_subjects_2{i}, 1))';
end

num_subjects = length(tt_intense_subjects_1);
featureMatArray_intense_subjects_1 = cell(1,num_subjects); % 1행 num_subjects열의 "cell" 배열 생성. 각각 "cell"에 매트릭스가 할당된다
featureMatArray_intense_subjects_2 = cell(1,num_subjects);

for i = 1:size(raw_intense_subjects_1, 1)
    featureMatArray_intense_subjects_1{i} = ExtractFeatureMat(raw_intense_subjects_1(i, :));
    featureMatArray_intense_subjects_2{i} = ExtractFeatureMat(raw_intense_subjects_2(i, :));
end


label_1 = zeros(size(featureMatArray_intense_subjects_1{1}, 1), 1);            % 안정상태 라벨
label_2 = ones(size(featureMatArray_intense_subjects_2{1}, 1), 1);             % 집중상태 라벨

dataMatArray_intense_subjects_1 = cell(1,num_subjects);
dataMatArray_intense_subjects_2 = cell(1,num_subjects);
% dataset = zeros(size(featureMatArray_intense_subjects_1{1}, 1) * num_subjects, size(featureMatArray_intense_subjects_1{1}, 1) + 1);
dataset = [];
for i = 1:length(featureMatArray_intense_subjects_1)
    dataMatArray_intense_subjects_1{i} = [featureMatArray_intense_subjects_1{i}, label_1];  % 안정상태 특징 (라벨 포함)
    dataMatArray_intense_subjects_2{i} = [featureMatArray_intense_subjects_2{i}, label_2];  % 집중상태 특징 (라벨 포함)
    dataset = [dataset; dataMatArray_intense_subjects_1{i}; dataMatArray_intense_subjects_2{i}];
end

X = dataset( : , 1:end-1);                          % X = 특징 행렬
y = dataset( :, end);                               % Y = 레이블(정답)

% X 정규화
X_normalized = (X - mean(X)) ./ std(X);
% 
% % 7개 특징을 PCA로 2차원으로 줄이기
% [coeff,score_pca,~,~,explained] = pca(X_normalized);
% 
% % PCA로 줄인 2차원 데이터로 SVM 모델 다시 학습
% X_train_pca = score_pca(training(cv),1:2);
% X_test_pca = score_pca(test(cv),1:2);
% 
% model_pca = fitcsvm(X_train_pca, y_train, 'KernelFunction', 'rbf');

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
Z_01_1 = cell2mat(ExtractChannelFromTT(tt01_1, 1));
Z_01_2 = cell2mat(ExtractChannelFromTT(tt01_2, 1));

Z_01_1 = Z_01_1';
Z_01_2 = Z_01_2';

features_01_1 = ExtractFeatureMat(Z_01_1);
features_01_2 = ExtractFeatureMat(Z_01_2);

X_validation = [features_01_1; features_01_2];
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

% % PCA 공간에서의 결정경계 시각화
% figure;
% gscatter(X_train_pca(:,1), X_train_pca(:,2), y_train, 'rb', 'ox');
% hold on;
% 
% % Mesh grid 설정
% d = 0.01;
% [x1Grid, x2Grid] = meshgrid(min(X_train_pca(:,1))-1:d:max(X_train_pca(:,1))+1, ...
%                             min(X_train_pca(:,2))-1:d:max(X_train_pca(:,2))+1);
% xGrid = [x1Grid(:), x2Grid(:)];
% 
% % 결정함수 계산
% [~,scores] = predict(model_pca, xGrid);
% 
% % 결정경계 그리기
% contour(x1Grid, x2Grid, reshape(scores(:,2), size(x1Grid)), [0 0], 'k');
% 
% % 서포트벡터 표시
% sv = model_pca.SupportVectors;
% plot(sv(:,1),sv(:,2),'ko','MarkerSize',10,'MarkerFaceColor','y');
% 
% hold off;
% 
% title('SVM Decision Boundary (PCA Reduced)');
% xlabel('Principal Component 1');
% ylabel('Principal Component 2');
% legend('Focused state (1)','Relaxed state (0)','Decision Boundary','Support Vectors');
% grid on;