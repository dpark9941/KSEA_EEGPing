function Z = ExtractChannelFromTT(tt, varargin)
% ExtractChannelFromTT: Time Table 데이터에서 채널 추출
% 사용법:
%   Z = ExtractChannelFromTT(tt)                  % 모든 채널 추출
%   Z = ExtractChannelFromTT(tt, channel_num)     % 특정 채널 추출
%
% 입력:
%   tt - Time Table 데이터
%   varargin - 선택적 입력 (channel_num: 추출할 채널 번호)
%
% 출력:
%   Z - 추출된 데이터 (행렬 형식)

    % 입력 인수 개수 확인
    if nargin == 1
        % 모든 채널 추출
        Z = table2array(tt); % Time Table을 배열로 변환
    elseif nargin == 2
        % 특정 채널 추출
        channel_num = varargin{1};
        if channel_num > width(tt) || channel_num < 1
            error('Invalid channel number. Must be between 1 and %d.', width(tt));
        end
        Z = table2array(tt(:, channel_num)); % 특정 채널의 데이터 추출
    else
        error('Invalid number of arguments. Expected 1 or 2 inputs.');
    end
end