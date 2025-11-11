# Project Management Canary Deployments

## How i do run this project?

1. Create deployment use `fortune-app-blue` files
```bash
kubectl create -f deployments/fortune-app-blue.yaml
```

2. Create service for `fortune-app-blue`
```bash
kubectl create -f services/fortune-app.yaml
```

3. Get the external IP
```bash 
kubectl get service fortune-app --watch
```

4. Then curling the /version endpoint.
```bash
curl http://<EXTERNAL-IP>/version
```

5. You can also use the output templating feature of kubectl to use curl as a one-liner:
```bash
curl http://`kubectl get svc fortune-app -o=jsonpath="{.status.loadBalancer.ingress[0].ip}"`/version
```

### Scale a Deployment

6. The replicas field can be most easily updated using the `kubectl scale` command:
```bash
kubectl scale deployment fortune-app-blue --replicas=5
```

7. Verify that are now 5 `fortune-app-blue` pods running:
```bash
kubectl get pods | grep fortune-app-blue | wc -l
```

8. Now scale back the application
```bash
kubectl scale deployment fortune-app-blue --replicas=3
```

9. Again, verify that you have the correct number of pods 
```bash
kubectl get pods | grep fortune-app-blue | wc -l
```

### Rolling Update 

10. To Trigger rolling update, i can simply change the version application and image
```bash
kubectl edit deployment fortune-app-blue
```

11. Find the image line and change version image from `1.0.0` to `2.0.0` 

12. Find the `env` section and the `APP_VERSION` variable change value `1.0.0` to value `2.0.0`

13. Save the new Deployment and you can also see new entry in the rollout history
```bash
kubectl rollout history deployment/fortune-app-blue
```

14. Run the following to pause the rollout 
```bash
kubectl rollout pause deployment/fortune-app-blue
```

15. Verify the current state of the rollout 
```bash
kubectl rollout status deployment/fortune-app-blue
```

16. Resume a rolling Update 
```bash
kubectl rollout resume deployment/fortune-app-blue
```

17. Running `status` command
```bash
kubectl rollout status deployment/fortune-app-blue
```

18. Roll Back and Update 
```bash
kubectl rollout undo deployment/fortune-app-blue
```
- example output:
```bash
student_04_e054dd34acd8@cloudshell:~/kubernetes (qwiklabs-gcp-03-3220aaebf8f3)$ curl http://`kubectl get svc fortune-app -o=jsonpath="{.status.loadBalancer.ingress[0].ip}"`/version
{"version":"1.0.0"}
```

### Create a Canary Deployment

19. Create canary deployment
```bash
kubectl create -f deployments/fortune-app-canary.yaml
```

20. Verify status Canary Deployments
```bash
kubectl get deployments
```

21. Verify the version being served by making requests to the service
```bash
for i in {1..10}; do curl -s http://`kubectl get svc fortune-app -o=jsonpath="{.status.loadBalancer.ingress[0].ip}"`/version; echo;
done
```

22. Most requests are served by version `1.0.0` and a small portion are served by `2.0.0`. This is because the Load Balancer distributes traffic to all `pods`, and most `pods` are `fortune-app-blue`, not `fortune-app-canary`.
- example output :
```bash
student_04_e054dd34acd8@cloudshell:~/kubernetes (qwiklabs-gcp-03-3220aaebf8f3)$ for i in {1..10}; do curl -s http://`kubectl get svc fortune-app -o=jsonpath="{.status.loadBalancer.ingress[0].ip}"`/version; echo;
done
{"version":"2.0.0"}

{"version":"1.0.0"}

{"version":"1.0.0"}

{"version":"1.0.0"}

{"version":"2.0.0"}

{"version":"1.0.0"}

{"version":"1.0.0"}

{"version":"1.0.0"}

{"version":"1.0.0"}

{"version":"1.0.0"}
```

This application was copied from Google Cloud Skill Boost. I only focused on application deployment.