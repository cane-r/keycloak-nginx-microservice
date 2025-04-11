local function startsWith(str, prefix)
    if not str or not prefix then
        return false
    end
    return str:sub(1, #prefix) == prefix
end

local function endsWith(str, suffix)
    if not str or not suffix then
        return false
    end
    return str:sub(-#suffix) == suffix
end

local function trim(str)
    if not str then
        return ""
    end
    return str:match("^%s*(.-)%s*$")
end

return {
    trim = trim,
    startsWith = startsWith,
    endsWith = endsWith
} 