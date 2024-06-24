Import-Module BcContainerHelper
Write-BcContainerHelperWelcomeText

$containerName = 'dorado-bc22'
$basePort = 10010
$password = 'N@vC)m'
$securePassword = ConvertTo-SecureString -String $password -AsPlainText -Force
$credential = New-Object pscredential 'navcom', $securePassword
$dbCred = New-Object pscredential 'docker_dorado', (ConvertTo-SecureString -String 'fds94fSDF0D3$' -AsPlainText -Force)
$auth = 'UserPassword'
#$artifactUrl = Get-BcArtifactUrl -type 'OnPrem' -country 'w1' -version '22.3.58346.58453' -select 'Closest'
$artifactUrl = Get-BcArtifactUrl -type 'Sandbox' -country 'w1' -version '22.5.59966.60134' -select 'Closest'
$licenseFile = 'C:\License\NAV.COM Dev 22 2023-09-26.bclicense'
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
    -includeAL `
    -includeTestFrameworkOnly `
    -includePerformanceToolkit `
    -updateHosts:$false `
    -databaseServer '192.168.2.2' `
    -databaseName 'k_dorado_bc22_v3' `
    -databaseCredential $dbCred `
    -enableTaskScheduler:$false `
    -WebClientPort $basePort `
	-ManagementServicesPort ($basePort+1) `
	-ClientServicesPort ($basePort+2) `
	-SoapServicesPort ($basePort+3) `
	-ODataServicesPort ($basePort+4) `
	-DeveloperServicesPort ($basePort+5) `
    -PublicDnsName "$($containerName).bc.nav.com.pl" `
    -PublishPorts @($basePort,($basePort+1),($basePort+2),($basePort+3),($basePort+4),($basePort+5)) `
    -myScripts @("C:\Install\BC_Docker_Script.ps1")

New-BcContainerBcUser `
    -containerName $containerName `
    -Credential $credential `
    -ChangePasswordAtNextLogOn:$false `
    -PermissionSetId 'SUPER' `
    -assignPremiumPlan:$true `
    -databaseCredential $dbCred

#Publish-BcContainerApp -containerName $containerName -appFile "C:\Install\Apps\NAV.COM_VFS_1.2.0.1.app" -skipVerification -syncMode Add -sync -upgrade
#Publish-BcContainerApp -containerName $containerName -appFile "C:\Install\Apps\Electronic Banking Base App_3.7.0.2_runtime_22.5.59966.60228.app" -skipVerification -syncMode Add -sync -upgrade
Publish-BcContainerApp -containerName $containerName -appFile "C:\Install\Apps\Polish Localization_5.4.0.7.app" -skipVerification -syncMode Add -sync -upgrade

Get-BcContainerEventLog -containerName $containerName
Get-BcContainerDebugInfo -containerName $containerName

Remove-BcContainer $containerName