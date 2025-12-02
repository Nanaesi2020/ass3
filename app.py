"""
Flask Web Application for ECS Fargate Deployment
Assignment 3 - Cloud Infrastructure
"""

from flask import Flask, render_template_string
import socket
import os
from datetime import datetime

app = Flask(__name__)

# HTML template with styling
HTML_TEMPLATE = """
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ECS Container Application</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            margin: 0;
            padding: 20px;
        }
        .container {
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(10px);
            border-radius: 20px;
            padding: 40px;
            box-shadow: 0 8px 32px 0 rgba(31, 38, 135, 0.37);
            border: 1px solid rgba(255, 255, 255, 0.18);
            max-width: 600px;
            text-align: center;
        }
        h1 {
            font-size: 2.5em;
            margin-bottom: 20px;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
        }
        .info-box {
            background: rgba(255, 255, 255, 0.05);
            border-radius: 10px;
            padding: 20px;
            margin: 20px 0;
            text-align: left;
        }
        .info-item {
            margin: 10px 0;
            font-size: 1.1em;
        }
        .label {
            font-weight: bold;
            color: #ffd700;
        }
        .footer {
            margin-top: 30px;
            font-size: 0.9em;
            opacity: 0.8;
        }
        .aws-logo {
            font-size: 3em;
            margin-bottom: 20px;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="aws-logo">☁️</div>
        <h1>{{ message }}</h1>
        <div class="info-box">
            <div class="info-item">
                <span class="label">Container Host:</span> {{ hostname }}
            </div>
            <div class="info-item">
                <span class="label">Server Time:</span> {{ timestamp }}
            </div>
            <div class="info-item">
                <span class="label">Platform:</span> AWS ECS Fargate
            </div>
            <div class="info-item">
                <span class="label">Region:</span> {{ region }}
            </div>
        </div>
        <div class="footer">
            🚀 Deployed with CI/CD Pipeline using CodePipeline & CodeBuild<br>
            📦 Container stored in Amazon ECR<br>
            🔒 Running in private subnets with ALB
        </div>
    </div>
</body>
</html>
"""

@app.route('/')
def home():
    """Main route - displays application information"""
    # Replace 'lastname' with your actual last name
    message = "Hello from Nana ECS Container"
    
    hostname = socket.gethostname()
    timestamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S UTC")
    region = os.environ.get('AWS_REGION', 'us-east-1')
    
    return render_template_string(
        HTML_TEMPLATE,
        message=message,
        hostname=hostname,
        timestamp=timestamp,
        region=region
    )

@app.route('/health')
def health():
    """Health check endpoint for ALB target group"""
    return {
        'status': 'healthy',
        'timestamp': datetime.now().isoformat(),
        'service': 'ecs-flask-app'
    }, 200

@app.route('/info')
def info():
    """Information endpoint"""
    return {
        'application': 'ECS Fargate Flask App',
        'version': '1.0.0',
        'hostname': socket.gethostname(),
        'platform': 'AWS ECS Fargate'
    }, 200

if __name__ == '__main__':
    # Run on port 80 for container
    port = int(os.environ.get('PORT', 80))
    app.run(host='0.0.0.0', port=port, debug=False)
