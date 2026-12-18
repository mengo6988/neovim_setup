-- ftplugin already runs once per matching buffer; the old BufEnter autocmd here
-- stacked a new global autocmd per buffer opened
-- \27 is Escape, written out so a rewrite of this file can't drop the raw byte again
vim.fn.setreg("r", "diwAMath.floor(Math.random() * \27pa))\27")
vim.fn.setreg("s", '0f"cs"`\27ysa`{\27')
vim.fn.setreg("c", 'vato\27f>i className=""\27i')
