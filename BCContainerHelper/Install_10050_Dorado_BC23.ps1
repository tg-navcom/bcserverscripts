Import-Module BcContainerHelper
Write-BcContainerHelperWelcomeText

$containerName = 'dorado-bc23'
$basePort = 10050
$password = 'N@vC)m'
$securePassword = ConvertTo-SecureString -String $password -AsPlainText -Force
$credential = New-Object pscredential 'navcom', $securePassword
$dbCred = New-Object pscredential 'docker_dorado', (ConvertTo-SecureString -String 'fds94fSDF0D3$' -AsPlainText -Force)
$auth = 'UserPassword'
$artifactUrl = Get-BcArtifactUrl -type 'Sandbox' -country 'w1' -version '23.1.0.0' -select 'Closest'
$licenseFile = 'C:\License\NAV.COM Dev 23 2024-08-19.bclicense'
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
    -databaseName 'k_dorado_bc23_v7' `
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
    -myScripts @('C:\Install\AdditionalSetup.ps1')

New-BcContainerBcUser `
    -containerName $containerName `
    -Credential $credential `
    -ChangePasswordAtNextLogOn:$false `
    -PermissionSetId 'SUPER' `
    -assignPremiumPlan:$true `
    -databaseCredential $dbCred

New-BcContainerBcUser `
    -containerName $containerName `
    -Credential (New-Object pscredential 'tg', (ConvertTo-SecureString -String 'N@vC)m' -AsPlainText -Force)) `
    -ChangePasswordAtNextLogOn:$false `
    -PermissionSetId 'SUPER' `
    -assignPremiumPlan:$true `
    -databaseCredential $dbCred

Publish-BcContainerApp -containerName $containerName -appFile "C:\Install\Apps\NAV.COM_VFS_1.3.0.0.app" -skipVerification -syncMode Add -sync -upgrade
Publish-BcContainerApp -containerName $containerName -appFile "C:\Install\Apps\Polish Localization_7.0.3.10_runtime_23.1.13431.13812.app" -skipVerification -syncMode Add -sync -upgrade
Publish-BcContainerApp -containerName $containerName -appFile "C:\Install\Apps\Electronic Banking Base App_4.2.0.1_runtime_23.1.13431.13846.app" -skipVerification -syncMode Add -sync -upgrade
Publish-BcContainerApp -containerName $containerName -appFile "C:\Install\Apps\Electronic Banking Extension PL_6.3.0.6_runtime_23.1.13431.13846.app" -skipVerification -syncMode Add -sync -upgrade
Publish-BcContainerApp -containerName $containerName -appFile "C:\Install\Apps\Microsoft__Exclude_ReportLayouts.app" -skipVerification -syncMode Add -sync -install
Publish-BcContainerApp -containerName $containerName -appFile "C:\Install\Apps\Microsoft_Intrastat Core_23.1.app" -skipVerification -syncMode Add -sync -install

Import-BcContainerLicense -containerName $containerName -licenseFile $licenseFile -restart

Get-BcContainerEventLog -containerName $containerName
Get-BcContainerDebugInfo -containerName $containerName

Remove-BcContainer $containerName