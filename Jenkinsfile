pipeline {
    agent any

    environment {
        JMETER_HOME  = 'C:\\Users\\ADMIN\\Documents\\apache-jmeter-5.6.3\\apache-jmeter-5.6.3'
        JMX_FILE     = "${env.WORKSPACE}\\New9sectokenrefreshscenario.jmx"
        RESULT_DIR   = "${env.WORKSPACE}\\result"
        REPORT_DIR   = "${env.WORKSPACE}\\Reports"
    }

    stages {
        stage('1. Environment & Path Check') {
            steps {
                bat '''
                    echo Checking JMeter installation and pulled JMX file...
                    dir "%WORKSPACE%"
                    if not exist "%JMETER_HOME%\\bin\\jmeter.bat" exit /b 1
                    if not exist "%JMX_FILE%" exit /b 1
                    if not exist "%RESULT_DIR%" mkdir "%RESULT_DIR%"
                    if not exist "%REPORT_DIR%" mkdir "%REPORT_DIR%"
                    echo All paths verified successfully.
                '''
            }
        }

        stage('2. Execute JMeter Performance Test') {
            steps {
                bat '''
                    call "%JMETER_HOME%\\bin\\jmeter.bat" -n -t "%JMX_FILE%" -l "%RESULT_DIR%\\results_%BUILD_NUMBER%.jtl"
                '''
            }
        }

        stage('3. Generate HTML Dashboard Report') {
            steps {
                bat '''
                    call "%JMETER_HOME%\\bin\\jmeter.bat" -g "%RESULT_DIR%\\results_%BUILD_NUMBER%.jtl" -o "%REPORT_DIR%\\Report_%BUILD_NUMBER%"
                '''
            }
        }
    }

    post {
        always {
            publishHTML([
                allowMissing: false,
                alwaysLinkToLastBuild: true,
                keepAll: true,
                reportDir: "Reports\\Report_${env.BUILD_NUMBER}",
                reportFiles: 'index.html',
                reportName: 'JMeter Performance Report',
                reportTitles: "Build #${env.BUILD_NUMBER} JMeter Dashboard"
            ])
        }
        success {
            echo "Build #${env.BUILD_NUMBER} completed! View 'JMeter Performance Report' in the left sidebar."
        }
        failure {
            echo "Pipeline failed! Check Console Output for details."
        }
    }
}