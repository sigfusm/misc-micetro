# This script is designed to be used as a change event hook in Micetro. It receives event data from Micetro in an XML format when events occur, 
# extracts the object type and name, and saves the event data to an XML file in the logs directory. 
# The filename is in the format of "yyyyMMdd_HHmmss-objectName.xml". Finally, it outputs a success message in XML format to stdout so 
# that Micetro knows the script executed successfully.

$micetroTypes = @("Unknown", "Suite", "DNSServer", "DHCPServer", "DNSZone", "DNSView", "Range", "DHCPScope", "IPAddress", 
		"DHCPReservation", "DHCPAddressPool", "DHCPGroup", "ADSite", "DNSRecord", "User", "Group", "DHCPExclusion", 
		"DHCPFailoverPeer", "DHCPLease", "Device", "Interface", "Folder", "DHCPSuperscope", "ADSiteLink", "AddressSpace", 
		"ADForest", "Appliance", "ChangeRequest", "CloudServiceAccount", "CloudNetwork", "Role", "XDNSGroup", "ReportDefinition", 
		"Report", "CloudService", "CloudAccountSubscription", "ClientClass", "Policy", "Agent", "Service", "XDNSProfile", "Organization")

$inputXml = [Console]::In.ReadToEnd()

[xml]$inDoc = $inputXml
$objectType = $inDoc.externalScriptParameters.object.type

$objectName = $micetroTypes[$objectType]
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"

$logFile = Join-Path -Path "logs" -ChildPath "$timestamp-$objectName.xml"

$inDoc | ForEach-Object {
    $_.Save($logFile)
}

$outDoc = [System.Xml.XmlDocument]::new()
$root = $outDoc.CreateElement("result")
$root.SetAttribute("success", "1")
$outDoc.AppendChild($root) | Out-Null

# Write to stdout
$outDoc.OuterXml