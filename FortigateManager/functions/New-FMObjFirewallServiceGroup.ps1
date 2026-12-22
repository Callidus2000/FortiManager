function New-FMObjFirewallServiceGroup {
    <#
    .SYNOPSIS
    Creates a firewall service-group object.

    .DESCRIPTION
    Creates a hashtable for a firewall service group with the supported FortiManager attributes.

    .PARAMETER Color
    Color of the group icon in the GUI.

    .PARAMETER Comment
    Comment for the group.

    .PARAMETER FabricObject
    Enable or disable the Security Fabric global object setting.

    .PARAMETER Member
    Names of the firewall services contained in the group.

    .PARAMETER Name
    Name of the service group.

    .PARAMETER Proxy
    Enable or disable the web proxy service group setting.

    .PARAMETER Uuid
    UUID for the group. FortiManager assigns one automatically when omitted.

    .PARAMETER NullHandler
    How empty values should be handled.

    .EXAMPLE
    New-FMObjFirewallServiceGroup -Name WebServices -Member HTTP,HTTPS

    Creates a service group object containing the HTTP and HTTPS services.
    #>
    [CmdletBinding()]
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute("PSUseShouldProcessforStateChangingFunctions", "")]
    param (
        [parameter(mandatory = $false, ParameterSetName = "default")]
        [long]$Color = -1,
        [parameter(mandatory = $false, ParameterSetName = "default")]
        [string]$Comment,
        [parameter(mandatory = $false, ParameterSetName = "default")]
        [ValidateSet("disable", "enable")]
        [string]$FabricObject,
        [parameter(mandatory = $false, ParameterSetName = "default")]
        [string[]]$Member,
        [parameter(mandatory = $true, ParameterSetName = "default")]
        [string]$Name,
        [parameter(mandatory = $false, ParameterSetName = "default")]
        [ValidateSet("disable", "enable")]
        [string]$Proxy,
        [parameter(mandatory = $false, ParameterSetName = "default")]
        [string]$Uuid,
        [ValidateSet("Keep", "RemoveAttribute", "ClearContent")]
        [parameter(mandatory = $false, ParameterSetName = "default")]
        $NullHandler = "RemoveAttribute"
    )
    $data = @{
        'color'         = $Color
        'comment'       = "$Comment"
        'fabric-object' = "$FabricObject"
        'member'        = @($Member)
        'name'          = "$Name"
        'proxy'         = "$Proxy"
        'uuid'          = "$Uuid"
    }
    return $data | Remove-FMNullValuesFromHashtable -NullHandler $NullHandler
}
