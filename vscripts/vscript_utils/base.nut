local __plugName = "VScriptUtils"

local __cnc = "ConstantNamingConvention"
local __nfnc = "NetPropFuncNamingConvention"
local __spns = "ScriptPlugins"

local ROOT = getroottable()

if (this != ROOT) {
    plugName <- __plugName

    cnc <- __cnc
    nfnc <- __nfnc
    spns <- __spns
}

local plugName = null

local cnc = null
local nfnc = null
local spns = null

if (this != ROOT) {
    plugName = this.plugName

    cnc = this.cnc
    nfnc = this.nfnc
    spns = this.spns
} else {
    plugName = __plugName

    cnc = __cnc
    nfnc = __nfnc
    spns = __spns
}

local selfPlugin = {
    name = plugName,
    loadedUtils = {},
}

// Too much.

if (!("ROOT" in ROOT)) {
    ::ROOT <- ROOT
}

if (!("CONST" in ROOT)) {
    ::CONST <- getconsttable()
}
local CONST = ::CONST

if (!(cnc in ROOT)) {
    foreach (enum_table in Constants) {
        foreach (name, value in enum_table) {
            if (value == null) {
                value = 0
            }

            CONST[name] <- value
            ROOT[name] <- value
        }
    }

    if (!(cnc in ROOT)) {
        ROOT[cnc] <- false
    }
}

if (!(nfnc in ROOT)) {
    foreach (k, v in ::NetProps.getclass()) {
        if (k == "IsValid") {
            continue
        }

        ROOT[k] <- ::NetProps[k].bindenv(::NetProps)
    }

    if (!(nfnc in ROOT)) {
        ROOT[nfnc] <- false
    }
}

if (!(spns in ROOT)) {
    ROOT[spns] <- {}
}

local spTblRef = ROOT[spns]

if (!(plugName in spTblRef)) {
    spTblRef[plugName] <- selfPlugin

    local pluginRef = spTblRef[plugName]
    local loadedUtils = pluginRef.loadedUtils

    pluginRef.LoadUtilSubPlugin <- function(strPath) {
        if (strPath in loadedUtils) {
            return false
        }

        loadedUtils[strPath] <- true
        IncludeScript(strPath, pluginRef)

        return true
    }
}

if (!("GetScriptPlugin" in ROOT)) {
    ROOT.GetScriptPlugin <- function(strName) {
        if (strName in spTblRef) {
            return spTblRef[strName]
        }

        return null
    }
}

if (!("LoadScriptPlugin" in ROOT)) {
    ROOT.LoadScriptPlugin <- function(strPath) {
        local plugInfo = {}

        IncludeScript(strPath, plugInfo)

        if (!("plugName" in plugInfo)) {
            return null
        }

        local strName = plugInfo.plugName

        if (strName in spTblRef) {
            return spTblRef[strName]
        }

        return null
    }
}
