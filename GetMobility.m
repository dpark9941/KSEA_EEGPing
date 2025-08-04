function mobility = GetMobility(segment)
%GETMOBILITY Summary of this function goes here
%   Detailed explanation goes here

mobility = sqrt(var(diff(segment)) / var(segment));

end

