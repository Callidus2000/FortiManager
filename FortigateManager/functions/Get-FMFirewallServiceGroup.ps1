function Get-FMFirewallServiceGroup {
    <#
    .SYNOPSIS
    Queries firewall service groups in an ADOM.

    .DESCRIPTION
    Queries firewall service groups in an ADOM.

    .PARAMETER Connection
    The API connection object.

    .PARAMETER ADOM
    The ADOM for the request. If omitted, the connection's active ADOM is used.

    .PARAMETER EnableException
    If set to True, errors will throw an exception.

    .PARAMETER Attr
    The name of the attribute to retrieve its datasource.

    .PARAMETER Fields
    Limit the output to the specified attributes.

    .PARAMETER Filter
    Filter the result according to a set of criteria. See about_FortigateManagerFilter.

    .PARAMETER GetUsed
    Include usage information.

    .PARAMETER Loadsub
    Enable or disable the return of sub-objects.

    .PARAMETER Option
    Set the fetch option for the request.

    .PARAMETER Range
    Limit the number of returned objects.

    .PARAMETER Sortings
    Specify the sorting of the returned result.

    .EXAMPLE
    Get-FMFirewallServiceGroup -ADOM PROD -Filter 'name -eq WebServices'

    Queries the WebServices group in the PROD ADOM.
    #>
    [CmdletBinding()]
    param (
        [parameter(Mandatory = $false)]
        $Connection = (Get-FMLastConnection),
        [string]$ADOM,
        [bool]$EnableException = $true,

        [parameter(mandatory = $false, ParameterSetName = "default")]
        [string]$Attr,
        [parameter(mandatory = $false, ParameterSetName = "default")]
        [ValidateSet("color", "comment", "fabric-object", "member", "name", "proxy", "uuid")]
        [string[]]$Fields,
        [parameter(mandatory = $false, ParameterSetName = "default")]
        [string[]]$Filter,
        [parameter(mandatory = $false, ParameterSetName = "default")]
        [long]$GetUsed = -1,
        [parameter(mandatory = $false, ParameterSetName = "default")]
        [long]$Loadsub = -1,
        [parameter(mandatory = $false, ParameterSetName = "default")]
        [ValidateSet("count", "scope member", "datasrc", "get reserved", "syntax")]
        [string]$Option,
        [parameter(mandatory = $false, ParameterSetName = "default")]
        [System.Object[]]$Range,
        [parameter(mandatory = $false, ParameterSetName = "default")]
        [System.Object[]]$Sortings
    )
    $Parameter = @{
        'attr'     = "$Attr"
        'fields'   = @($Fields)
        'filter'   = ($Filter | ConvertTo-FMFilterArray)
        'get used' = $GetUsed
        'loadsub'  = $Loadsub
        'option'   = "$Option"
        'range'    = @($Range)
        'sortings' = @($Sortings)
    } | Remove-FMNullValuesFromHashtable -NullHandler RemoveAttribute
    $explicitADOM = Resolve-FMAdom -Connection $Connection -Adom $ADOM -EnableException $EnableException
    $apiCallParameter = @{
        EnableException     = $EnableException
        Connection          = $Connection
        LoggingAction       = "Get-FMFirewallServiceGroup"
        LoggingActionValues = $explicitADOM
        method              = "get"
        Parameter           = $Parameter
        Path                = "/pm/config/adom/$explicitADOM/obj/firewall/service/group"
    }

    $result = Invoke-FMAPI @apiCallParameter
    Write-PSFMessage "Result-Status: $($result.result.status)"
    return $result.result.data
}
