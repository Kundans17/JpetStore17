pipeline {
    agent any

    // 1. Environment / Parameter Setup (Build with Parameters in Jenkins)
    parameters {
        choice(name: 'TARGET_ENV', choices: ['SIT', 'UAT', 'PERF'], description: 'Select target environment')
        string(name: 'USERS', defaultValue: '1', description: 'Number of Virtual Users (Threads)')
        string(name: 'RAMP_UP', defaultValue: '1', description: 'Ramp-up period in seconds')
        string(name: 'DURATION', defaultValue: '120', description: 'Test duration in seconds')
        string(name: 'SCRIPT_NAME', defaultValue: 'New9sectokenrefreshscenario.jmx', description: 'JMeter script filename')
    }

    environment {
        JMETER_HOME = 'C:\\Users\\ADMIN\\Documents\\apache-jmeter-5.6.3\\apache-jmeter-5.6.3'
        RESULTS_DIR = 'results'
    }

    stages {
        stage('Checkout Code') {
            steps {
                git branch: 'main',
                    credentialsId: 'f5476516-4a2e-49c0-a8f9-5200b81209db',
                    url: 'https://github.com/Kundans17/JpetStore17.git'
            }
        }

        stage('Clean Previous Results') {
            steps {
                bat """
                    if exist "${RESULTS_DIR}" rmdir /s /q "${RESULTS_DIR}"
                    mkdir "${RESULTS_DIR}\\html_report"
                """
            }
        }

        stage('Execute JMeter Load Test') {
            steps {
                // Passing Jenkins build parameters into JMeter using -J flags
                bat """
                    call "${JMETER_HOME}\\bin\\jmeter.bat" -n ^
                    -t "${env.WORKSPACE}\\${params.SCRIPT_NAME}" ^
                    -Jenv=${params.TARGET_ENV} ^
                    -Jusers=${params.USERS} ^
                    -Jrampup=${params.RAMP_UP} ^
                    -Jduration=${params.DURATION} ^
                    -l "${RESULTS_DIR}\\result.jtl" ^
                    -e -o "${RESULTS_DIR}\\html_report"
                """
            }
        }
    }

    post {
        always {
            // Archive JTL and HTML report even if the build fails
            archiveArtifacts artifacts: "${RESULTS_DIR}/*/", allowEmptyArchive: true

            // Publish HTML Dashboard directly inside Jenkins sidebar
            publishHTML([
                allowMissing: true,
                alwaysLinkToLastBuild: true,
                keepAll: true,
                reportDir: "${RESULTS_DIR}\\html_report",
                reportFiles: 'index.html',
                reportName: 'JMeter Performance Report',
                reportTitles: "Build #${env.BUILD_NUMBER} (${params.TARGET_ENV}) JMeter Dashboard"
            ])
        }
        success {
            echo "Performance test completed successfully for ${params.TARGET_ENV} with ${params.USERS} users."
        }
        failure {
            echo "Performance test failed! Check logs and HTML report."
        }
    }
}