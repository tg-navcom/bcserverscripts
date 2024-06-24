Import-Module BcContainerHelper
Write-BcContainerHelperWelcomeText

$basePort = 10030
$containerName = 'blyss-bc21'
$password = 'N@vC)m'
$securePassword = ConvertTo-SecureString -String $password -AsPlainText -Force
$credential = New-Object pscredential 'navcom', $securePassword
$dbCred = New-Object pscredential 'docker_blyss', (ConvertTo-SecureString -String '29(dsaXzS$' -AsPlainText -Force)
$auth = 'UserPassword'
$artifactUrl = Get-BcArtifactUrl -type 'OnPrem' -country 'w1' -version '21.0.49939.49984' -select Closest
#$licenseFile = 'C:\License\4944962_BC22_2023-07-12.bclicense'
$licenseFile = 'C:\License\NAV.COM Dev 21 2024-03-06.bclicense'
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
    -memoryLimit 3G `
    -includeAL `
    -updateHosts `
    -databaseServer '192.168.2.2' `
    -databaseName 'k_blyss_bc21_1' `
    -databaseCredential $dbCred `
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

Import-BcContainerLicense -containerName $containerName -licenseFile $licenseFile -restart

Remove-BcContainer $containerName