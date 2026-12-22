function Update-FMFirewallServiceGroup {
    <#
    .SYNOPSIS
    Updates existing firewall service groups.

    .DESCRIPTION
    Updates existing firewall service groups in an ADOM.

    .PARAMETER Connection
    The API connection object.

    .PARAMETER ADOM
    The ADOM for the request. If omitted, the connection's active ADOM is used.

    .PARAMETER Name
    The existing group name. Use this when the group's name is being changed.

    .PARAMETER ServiceGroup
    The updated service group object.

    .PARAMETER RevisionNote
    The change note saved for this revision.

    .PARAMETER EnableException
    If set to True, errors will throw an exception.

    .EXAMPLE
    $group = Get-FMFirewallServiceGroup -ADOM PROD -Filter 'name -eq WebServices' |
        ConvertTo-PSFHashtable
    $group.member = @('HTTP', 'HTTPS', 'SSH')
    $group | Update-FMFirewallServiceGroup -ADOM PROD

    Updates the members of the WebServices service group.
    #>
    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
    param (
        [parameter(Mandatory = $false)]
        $Connection = (Get-FMLastConnection),
        [string]$ADOM,
        [parameter(mandatory = $true, ValueFromPipeline = $true, ParameterSetName = "default")]
        [object[]]$ServiceGroup,
        [string]$Name,
        [string]$RevisionNote,
        [bool]$EnableException = $true
    )
    begin {
        $serviceGroupList = @()
        $explicitADOM = Resolve-FMAdom -Connection $Connection -Adom $ADOM
        Write-PSFMessage "`$explicitADOM=$explicitADOM"
        $validAttributes = Get-PSFConfigValue -FullName 'FortigateManager.ValidAttr.FirewallServiceGroups'
    }
    process {
        $ServiceGroup | ForEach-Object { $serviceGroupList += $_ | ConvertTo-PSFHashtable -Include $validAttributes }
    }
    end {
        if ($serviceGroupList.count -gt 1 -and $Name) {
            Stop-PSFFunction -AlwaysWarning -EnableException $EnableException -Message "Usage of -Name and more than one -ServiceGroup is not permitted"
            return
        }
        $apiCallParameter = @{
            RevisionNote        = $RevisionNote
            EnableException     = $EnableException
            Connection          = $Connection
            LoggingAction       = "Update-FMFirewallServiceGroup"
            LoggingActionValues = @($serviceGroupList.count, $explicitADOM, $Name)
            method              = "update"
            Path                = "/pm/config/adom/$explicitADOM/obj/firewall/service/group"
            Parameter           = @{
                "data" = $serviceGroupList
            }
        }
        if ($Name) {
            $apiCallParameter.Path = "/pm/config/adom/$explicitADOM/obj/firewall/service/group/$($Name | ConvertTo-FMUrlPart)"
            $apiCallParameter.Parameter.data = $serviceGroupList[0]
        }
        $target = if ($Name) {
            "service group '$Name' in ADOM '$explicitADOM'"
        }
        else {
            "service groups in ADOM '$explicitADOM'"
        }
        if ($PSCmdlet.ShouldProcess($target, "Update")) {
            $result = Invoke-FMAPI @apiCallParameter
            if (-not $EnableException) {
                return ($null -ne $result)
            }
        }
    }
}
