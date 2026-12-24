# anime-adventure-bugs

Recon and bug-test scripts for Anime Adventures (place `8304191830`), run with Potassium.

Raw URLs (always fresh, cache-buster included):

```lua
-- dump client data tables (banners, shops, traits)
loadstring(game:HttpGet("https://raw.githubusercontent.com/VoinClaster/anime-adventure-bugs/main/aa_data8.lua?nocache=" .. os.time()))()

-- trace remote calls (name + args), then getgenv().AA_DUMP()
loadstring(game:HttpGet("https://raw.githubusercontent.com/VoinClaster/anime-adventure-bugs/main/aa_trace7.lua?nocache=" .. os.time()))()
```

## Files

| file | what it does |
|---|---|
| `aa_recon1.lua` | list remote endpoints and scripts (first pass) |
| `aa_recon2.lua` | compact list of `endpoints.client_to_server` / `server_to_client` + `src` tree |
| `aa_recon3.lua` | search remote names in bytecode + decompile context (data modules hit the limit) |
| `aa_recon4.lua` | same, only client roots (no callers found) |
| `aa_recon5.lua` | where client scripts live + `main` listing |
| `aa_trace6.lua` | `__namecall` trace of `InvokeServer`/`FireServer` with args (v1, spams look_server) |
| `aa_trace7.lua` | filtered + deduped trace; `getgenv().AA_DUMP()` copies log to clipboard |
| `aa_data8.lua` | dumps `src.Data.Banners`, `ItemsForSale`, `ShopItems`, `StatRerollOdds`, `Traits` |
| `freeze_probe.lua` | Meme Defense save-freeze vector probe (kept for reference) |
