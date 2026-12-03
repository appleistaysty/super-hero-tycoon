-- Remotes
-- Single source of truth for remote names. Reference remotes by key
-- (Remotes.PurchaseButton) everywhere — never by string literal.
-- The actual RemoteEvent/RemoteFunction instances are created on the
-- server at boot from this table.

return {
	-- client -> server
	PurchaseButton = "PurchaseButton", -- args: buttonId (string). Nothing else. Ever.
	RequestRebirth = "RequestRebirth",

	-- server -> client
	CashChanged = "CashChanged", -- args: newCash (number)
	Effect = "Effect", -- args: effectName (string), position (Vector3)
	ProfileReady = "ProfileReady",
}
