local strEventsArray = "EventHooks"
local strGameEvent = "OnGameEvent_"

// This is an one event in a scope to many callbacks / functions routine.
//
// You can structure many events in a scope to one callback / function
// and multiple collect calls without using this function.
//
// You must use __CollectGameEventCallbacks(scope) in both cases.
//
// Cleaning is done by deleting the scope itself.
function HookEvent(strEvent, funcCallback, hScope = getroottable()) {
    if (!(strEventsArray in hScope)) {
        hScope.EventHooks <- {}
    }

    if (!(strEvent in hScope.EventHooks)) {
        hScope.EventHooks[strEvent] <- []
    }

    //    if (hScope.EventHooks[strEvent].find(funcCallback) != null) {
    //        //printl("Event callback already added")
    //
    //        return 1
    //    }

    hScope.EventHooks[strEvent].append(funcCallback)

    if ((strGameEvent + strEvent) in hScope) {
        return 2
    }

    hScope[strGameEvent + strEvent] <- function(hParams) {
        if (!(strEvent in this.EventHooks)) {
            return
        }

        foreach (iIndex, funcEventCb in this.EventHooks[strEvent]) {
            funcEventCb(hParams)
        }
    }
}

function UnhookEvent(strEvent, funcCallback, hScope = getroottable()) {
    if (!(strEventsArray in hScope)) {
        //printl("No events hooked")

        return 1
    }

    if (!(strEvent in hScope.EventHooks)) {
        //printl("Event not hooked")

        return 2
    }

    local iFuncIndex = hScope.EventHooks[strEvent].find(funcCallback)

    if (iFuncIndex == null) {
        //printl("Event callback not found")

        return 3
    }

    hScope.EventHooks[strEvent].remove(iFuncIndex)

    if (hScope.EventHooks[strEvent].len() == 0) {
        delete hScope.EventHooks[strEvent]

        return 4
    }

    return 5
}
