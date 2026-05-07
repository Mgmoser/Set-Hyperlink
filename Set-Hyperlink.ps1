Function Set-Hyperlink {
	[cmdletBinding()]
	[alias('shl')]
	param(
		[string]$DisplayName,
		[string]$URL
	)
	Add-Type -AssemblyName System.Windows.Forms
# 1. Ensure url has https://
	if ($URL -notmatch '^https://.*'){
		$URL = "https://" + $URL
	}

# 2. Build the HTML fragment
	$htmlFragment = "<a href='$url'>$displayName</a>"

# 3. Construct the mandatory Windows HTML Clipboard Header
# This header tells Windows exactly where the HTML and Fragment start/end.
	$htmlHeader = @"
	Version:0.9
	StartHTML:0000000000
	EndHTML:0000000000
	StartFragment:0000000000
	EndFragment:0000000000
	<html>
	<body>
	<!--StartFragment-->$htmlFragment<!--EndFragment-->
	</body>
	</html>
"@

# 4. Calculate byte offsets (Standard UTF-8 encoding)
	$encoding = [System.Text.Encoding]::UTF8
	$bytes = $encoding.GetBytes($htmlHeader)

# Replace placeholders with actual byte counts
	$startHtml = $htmlHeader.IndexOf("<html>")
	$endHtml = $bytes.Length
	$startFrag = $htmlHeader.IndexOf("<!--StartFragment-->") + "<!--StartFragment-->".Length
	$endFrag = $htmlHeader.IndexOf("<!--EndFragment-->")

	$finalHtml = $htmlHeader `
	    -replace "StartHTML:0000000000", ("StartHTML:{0:D10}" -f $startHtml) `
	    -replace "EndHTML:0000000000", ("EndHTML:{0:D10}" -f $endHtml) `
	    -replace "StartFragment:0000000000", ("StartFragment:{0:D10}" -f $startFrag) `
	    -replace "EndFragment:0000000000", ("EndFragment:{0:D10}" -f $endFrag)

# 5. Set the DataObject
	$dataObj = New-Object System.Windows.Forms.DataObject
# Set HTML format for apps that support rich text
	$dataObj.SetData([System.Windows.Forms.DataFormats]::Html, $finalHtml)
# Set Plain Text as a fallback (will just show the URL or Name)
	$dataObj.SetData([System.Windows.Forms.DataFormats]::Text, $url)

# Apply to clipboard (True = remains after script closes)
	[System.Windows.Forms.Clipboard]::SetDataObject($dataObj, $true)
}
