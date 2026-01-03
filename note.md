# Deploy with minikube

 - 1. minikube start with docker
 ```
    minikube start --driver=docker
 ```
 - 2. ingress add to minikube 
 ```
    minikube addons enable ingress
 ``` 
 - 3. Get ip from minikube
 ```
    minikube ip
 ```
 - 4. Start minikube tunnel for getting response
 ```
    minikube tunnel 
 ```
 when enable tunneling then nginx ingress controller switch to load balancer
 - 