BeforeAll {
    $script:ServiceGroupAttributes = @('color', 'comment', 'fabric-object', 'member', 'name', 'proxy', 'uuid')
    $script:LastApiCall = $null

    function Write-PSFMessage { }
    function Get-FMLastConnection { return 'test-connection' }
    function Resolve-FMAdom { return 'test-adom' }
    function ConvertTo-FMFilterArray {
        param([Parameter(ValueFromPipeline = $true)]$Filter)
        process { return ,$Filter }
    }
    function Get-PSFConfigValue {
        param([string]$FullName)
        return $script:ServiceGroupAttributes
    }
    function ConvertTo-PSFHashtable {
        param(
            [Parameter(ValueFromPipeline = $true)]$InputObject,
            [string[]]$Include
        )
        process {
            $result = @{}
            if ($InputObject -is [System.Collections.IDictionary]) {
                foreach ($key in $InputObject.Keys) {
                    if (-not $Include -or $key -in $Include) {
                        $result[$key] = $InputObject[$key]
                    }
                }
            }
            else {
                foreach ($property in $InputObject.PSObject.Properties) {
                    if (-not $Include -or $property.Name -in $Include) {
                        $result[$property.Name] = $property.Value
                    }
                }
            }
            return $result
        }
    }
    function ConvertTo-FMUrlPart {
        param([Parameter(ValueFromPipeline = $true)][string]$InputObject)
        process { return $InputObject -replace '/', '\/' }
    }
    function Stop-PSFFunction {
        param([string]$Message)
        throw $Message
    }
    function Invoke-FMAPI {
        param(
            $EnableException,
            $Connection,
            $LoggingAction,
            $LoggingActionValues,
            $RevisionNote,
            $method,
            $Path,
            $Parameter
        )
        $script:LastApiCall = @{
            method = $method
            Path = $Path
            Parameter = $Parameter
            LoggingAction = $LoggingAction
        }
        return @{ result = @{ status = 0; data = @(@{ name = 'WebServices' }) } }
    }

    . "$PSScriptRoot\..\..\internal\functions\Remove-FMNullValuesFromHashtable.ps1"
    . "$PSScriptRoot\..\..\functions\Get-FMFirewallServiceGroup.ps1"
    . "$PSScriptRoot\..\..\functions\Add-FMFirewallServiceGroup.ps1"
    . "$PSScriptRoot\..\..\functions\Update-FMFirewallServiceGroup.ps1"
    . "$PSScriptRoot\..\..\functions\New-FMObjFirewallServiceGroup.ps1"
}

Describe 'Firewall service-group functions' {
    It 'Builds a service-group object with only specified attributes' {
        $group = New-FMObjFirewallServiceGroup -Name WebServices -Member HTTP, HTTPS -Color 7

        $group.name | Should -Be 'WebServices'
        $group.member | Should -Be @('HTTP', 'HTTPS')
        $group.color | Should -Be 7
        $group.ContainsKey('uuid') | Should -BeFalse
    }

    It 'Queries service groups from the ADOM endpoint' {
        $groups = Get-FMFirewallServiceGroup -Connection test-connection -ADOM test-adom -Fields name -Filter 'name -eq WebServices'

        $groups.name | Should -Be 'WebServices'
        $script:LastApiCall.method | Should -Be 'get'
        $script:LastApiCall.Path | Should -Be '/pm/config/adom/test-adom/obj/firewall/service/group'
    }

    It 'Adds service groups and supports overwrite' {
        $group = New-FMObjFirewallServiceGroup -Name WebServices -Member HTTP, HTTPS
        $group['unexpected'] = 'ignored'
        $group | Add-FMFirewallServiceGroup -Connection test-connection -ADOM test-adom -Overwrite

        $script:LastApiCall.method | Should -Be 'set'
        $script:LastApiCall.Path | Should -Be '/pm/config/adom/test-adom/obj/firewall/service/group'
        $script:LastApiCall.Parameter.data[0].name | Should -Be 'WebServices'
        $script:LastApiCall.Parameter.data[0].ContainsKey('unexpected') | Should -BeFalse
    }

    It 'Updates one group by its old name using a single data object' {
        $group = New-FMObjFirewallServiceGroup -Name RenamedGroup -Member HTTP
        $group | Update-FMFirewallServiceGroup -Connection test-connection -ADOM test-adom -Name OldGroup

        $script:LastApiCall.method | Should -Be 'update'
        $script:LastApiCall.Path | Should -Be '/pm/config/adom/test-adom/obj/firewall/service/group/OldGroup'
        $script:LastApiCall.Parameter.data.name | Should -Be 'RenamedGroup'
    }

    It 'Does not call the API when WhatIf is requested' {
        $script:LastApiCall = $null
        $group = New-FMObjFirewallServiceGroup -Name WebServices -Member HTTP
        $group | Update-FMFirewallServiceGroup -Connection test-connection -ADOM test-adom -WhatIf

        $script:LastApiCall | Should -BeNullOrEmpty
    }
}
