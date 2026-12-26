::MSU.Class.ModSourceGitHub <- class extends ::MSU.Class.ModSource
{
	static ModSourceDomain = ::MSU.Class.RegistrySystem.ModSourceDomain.GitHub;
	static Regex = regexp("https:\\/\\/github\\.com\\/([-\\w]+)\\/([-\\w]+)");
	static BadURLMessage = "A GitHub link must be a link to a specific repository, e.g. 'https://github.com/MSUTeam/MSU' Check to make sure there's not an issue with your URL and that it is formatted the same way as the MSU URL.";
	static Icon = "github";
	DirectDownload = true;

	function setUpdateCheckURL()
	{
		local capture = this.Regex.capture(this.__BaseURL);
		this.__UpdateCheckURL = "https://api.github.com/repos/" + ::MSU.regexMatch(capture, this.__BaseURL, 1) + "/" + ::MSU.regexMatch(capture, this.__BaseURL, 2) + (this.Prefix == "" ? "/releases/latest" : "/releases?per_page=100");
	}

	function setTargetURL( _data )
	{
		if (this.DirectDownload && _data.assets.len() > 0) this.__TargetURL = _data.assets[0].browser_download_url;
		else this.__TargetURL = _data.html_url;
	}

	function extractRelease( _data )
	{
		if (this.Prefix != "") return this.extractPrefixedRelease(_data);
		this.setTargetURL(_data);
		return {Version = _data.tag_name, Changes = _data.body};
	}

	function extractPrefixedRelease( _releases )
	{
		local latest = null, maxVersion = "0.0.0";
		foreach (release in _releases)
		{
			if (release.prerelease || !::MSU.String.startsWith(release.tag_name, this.Prefix)) continue;
			local version = release.tag_name.slice(this.Prefix.len());
			if (!::MSU.SemVer.isSemVer(version) || !::MSU.SemVer.compareVersionWithOperator(version, ">", maxVersion)) continue;
			latest = release;
			maxVersion = version;
		}
		if (latest == null) return null;
		this.setTargetURL(latest);
		return {Version = maxVersion, Changes = latest.body};
	}
}
