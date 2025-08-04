function complexity = GetComplexity(segment)
%GETCOMPLEXITY Summary of this function goes here
%   Detailed explanation goes here

complexity = GetMobility(diff(segment)) / GetMobility(segment);

end

