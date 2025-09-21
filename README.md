# nomad-aws
Nomad on AWS: A Modern MLOps Project
Hey there!  Welcome to my project. This repository is all about building a solid, production-ready Nomad cluster on AWS. My goal was to show how to set up a secure, scalable, and resilient system using a bunch of awesome tools that work together seamlessly.

The Big Picture: What's Happening Here?
Think of this as a fully automated factory for running applications. I've used a few key technologies to make it all work:

Terraform (Infrastructure as Code): Instead of manually clicking buttons in the AWS console, I wrote a blueprint for the entire infrastructure. This means I can create, update, and tear down the whole system with a single command. It’s consistent, repeatable, and keeps everything in version control.

Nomad (Workload Orchestration): Nomad is the manager of our factory. It takes our application (a simple "hello world" container) and finds the best machine to run it on. It ensures the app is always up and running, and it can easily handle more work by scaling our fleet of Nomad clients.

Secure by Design: Security wasn't an afterthought. The core components of the cluster live in private, secluded areas of the network. We only allow traffic in through a secure front door (an Application Load Balancer), and all communication within the cluster is encrypted. Nomad's own built-in security features, like Access Control Lists (ACLs), are also enabled to protect the API and UI.

Automated with CI/CD: The whole process is on autopilot! A GitHub Actions pipeline automatically handles the deployment whenever I make a change to the code. This is what's called a GitOps workflow, and it makes deployments fast, safe, and transparent.

Ready to Deploy? Let's Go!
You can spin up this whole environment with just a few steps.

Prerequisites:

An AWS account.

The AWS CLI and Terraform (v1.0+) installed on your computer.

Make sure your AWS credentials are set up on your machine and also as GitHub Secrets in your repository.

Instructions:

Clone this repository to your local machine.

Open your terminal, navigate to the terraform/ folder, and run terraform init. This gets everything ready.

Next, run terraform apply. This command will show you a preview of what it's about to build. Type yes when prompted to start the deployment.

Alternatively, you can skip the manual steps and just push your code to the main branch of your GitHub repository. The magic of GitHub Actions will take over and deploy everything for you!