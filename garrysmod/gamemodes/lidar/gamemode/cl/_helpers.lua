local vmatrixmeta = FindMetaTable("VMatrix")
local playermeta = FindMetaTable("Player")

function CLIENT_IFTP()
	return CLIENT and IsFirstTimePredicted()
end

local matrixdatatmp = {{0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 1}}
local mtmp = {{0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 1}}
function vmatrixmeta:FastToTable(tbl)
	if !tbl then tbl = table.Copy(mtmp) end
	 --[[Ditch the 4th row (we don't need it)]]
	local tbl1, tbl2, tbl3 = tbl[1], tbl[2], tbl[3]
	tbl1[1],tbl1[2],tbl1[3],tbl1[4],
	tbl2[1],tbl2[2],tbl2[3],tbl2[4],
	tbl3[1],tbl3[2],tbl3[3],tbl3[4] = self:Unpack()
	return tbl
end

function LerpL(t,a,b)

return a + (b - a) * t

end

function LerpC(t,a,b,powa)

return a + (b - a) * math.pow(t,powa)

end