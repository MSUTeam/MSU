::MSU.MH.hook("scripts/crafting/blueprint", function(q) {
	// The crafting screen shows the description as html, BBCode there is printed as is
	q.getDescription = @(__original) function()
	{
		local ret = __original();
		if (this.m.PreviewCraftable == null) return ret;
		local prefix = this.m.PreviewCraftable.__MSU_getDescriptionPrefix();
		return ::MSU.String.startsWith(ret, prefix) ? ret.slice(prefix.len()) : ret;
	}
});
