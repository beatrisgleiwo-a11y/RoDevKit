local Review = {}
local oldSpeed = 8

--- Count objects below a root after a short delay.
function Review.count(root: Instance): number
    wait(0.1)
    return #root:GetDescendants()
end

return Review
