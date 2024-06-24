Import-Module BcContainerHelper
Write-BcContainerHelperWelcomeText

$basePort = 10040
$containerName = 'upgradeapp-bc22'
$password = 'N@vC)m'
$securePassword = ConvertTo-SecureString -String $password -AsPlainText -Force
$credential = New-Object pscredential 'navcom', $securePassword
$auth = 'UserPassword'
$artifactUrl = Get-BcArtifactUrl -type 'OnPrem' -country 'w1' -version '22' -select Latest
$licenseFile = 'C:\License\4944962_BC22_2023-07-12.bclicense'
New-BcContainer `
    -accept_eula `
    -containerName $containerName `
    -credential $credential `
    -auth $auth `
    -artifactUrl $artifactUrl `
    -imageName $containerName `
    -multitenant:$false `
    -assignPremiumPlan `
    -licenseFile $licenseFile `
    -isolation 'process' `
    -memoryLimit 4G `
    -sqlMemoryLimit 400M `
    -dumpEventLog:$false `
    -doNotCheckHealth `
    -doNotExportObjectsToText:$true `
    -includeAL `
    -updateHosts:$false `
    -enableTaskScheduler:$false `
    -WebClientPort $basePort `
	-ManagementServicesPort ($basePort+1) `
	-ClientServicesPort ($basePort+2) `
	-SoapServicesPort ($basePort+3) `
	-ODataServicesPort ($basePort+4) `
	-DeveloperServicesPort ($basePort+5) `
    -PublicDnsName "$($containerName).bc.nav.com.pl" `
    -PublishPorts @($basePort,($basePort+1),($basePort+2),($basePort+3),($basePort+4),($basePort+5))

New-BcContainerBcUser `
    -containerName $containerName `
    -Credential $credential `
    -ChangePasswordAtNextLogOn:$false `
    -PermissionSetId 'SUPER' `
    -assignPremiumPlan:$true `
    -databaseCredential $dbCred

Get-BcContainerEventLog -containerName $containerName
Get-BcContainerDebugInfo -containerName $containerName

Remove-BcContainer $containerName