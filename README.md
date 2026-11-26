# TASK 4: IMPLEMENT GITOPS-BASED DELIVERY
**Enterprise Disaster Recovery Project**

- **Student Name:** Omm
- **Roll Number:** 2301730333
- **Repository:** https://github.com/ighomm/enterprise-disaster-recovery.git
- **Date:** November 26, 2026

---

### Objective
Implement GitOps-based delivery using Git as the source of truth and Argo CD to reconcile Kubernetes resources.

---

### 1. Implementation Overview
The project uses a Git repository to store Kubernetes deployment manifests. Argo CD is configured to monitor the repository and deploy the resources into the Kubernetes cluster. The active recovery Service was changed to route traffic to the Green environment, and the manifest was committed and pushed so that Git reflects the live configuration.

---

### 2. Key Steps Completed
• Updated the `recovery-active` Service selector in the Kubernetes manifest to target `recovery-green`.  
• Saved the manifest change in the `k8s` directory.  
• Committed the change to the master branch with commit message: `“Update active recovery service to green”`.  
• Pushed the commit to the remote GitHub repository.  
• Triggered synchronization in Argo CD using the latest Git revision.  
• Verified that the application health was Healthy and synchronization status was Synced.  

---

### 3. Git Commit Evidence
The configuration change was recorded in Git. The commit hash shown in the terminal is `da3be99`, and the push to origin/master completed successfully.

```powershell
PS C:\Users\ommro\enterprise-disaster-recovery> git commit -m "Update active recovery service to green"
[master da3be99] Update active recovery service to green
 1 file changed, 1 insertion(+), 1 deletion(-)
PS C:\Users\ommro\enterprise-disaster-recovery> git push origin master
Enumerating objects: 7, done.
Counting objects: 100% (7/7), done.
Delta compression using up to 12 threads
Compressing objects: 100% (3/3), done.
Writing objects: 100% (4/4), 377 bytes | 94.00 KiB/s, done.
Total 4 (delta 2), reused 0 (delta 0), pack-reused 0 (from 0)
remote: Resolving deltas: 100% (2/2), completed with 2 local objects.
To https://github.com/ighomm/enterprise-disaster-recovery.git
   123fcb8..da3be99 master -> master
PS C:\Users\ommro\enterprise-disaster-recovery>
```
*Figure 2. Git commit and push completed successfully; the change was committed as da3be99.*

---

### 4. Kubernetes Manifest Evidence
The recovery-active Service uses the recovery-green selector and exposes port 80, forwarding traffic to container port 3000.

```yaml
---
apiVersion: v1
kind: Service
metadata:
  name: recovery-green
spec:
  selector:
    app: recovery-green
  ports:
    - port: 3000
      targetPort: 3000

---
apiVersion: v1
kind: Service
metadata:
  name: recovery-active
spec:
  selector:
    app: recovery-green
  ports:
    - port: 80
      targetPort: 3000
```
*Figure 1. Kubernetes manifest updated so the recovery-active Service selects the Green environment.*

---

### 5. Argo CD Synchronization
Argo CD was synchronized against the latest revision. The synchronization panel showed the intended Kubernetes resources selected, with Prune and other optional settings left disabled.

*Figure 3. Argo CD synchronization panel with the Git revision and resources selected for synchronization.*

---

### 6. Final Verification
After synchronization, the Argo CD application view showed Healthy and Synced, and the last sync was successful. The resource tree also displayed the database, active Service, Blue and Green Services, and their Deployments/Pods.

*Figure 4. Argo CD reports the application Healthy and Synced, with all resources synchronized.*

---

### 7. Result

| Verification | Result |
| :--- | :--- |
| **Student Name** | Omm |
| **Roll Number** | **2301730333** |
| **Git repository updated** | **Completed** |
| **Commit and push** | **Completed (da3be99)** |
| **Active Service selector** | `recovery-green` |
| **Argo CD Sync Status** | `Synced` |
| **Argo CD Application Health** | `Healthy` |
| **Task 4** | **Completed** |

---

### Conclusion
GitOps-based delivery was demonstrated successfully. The desired state was updated in Git, pushed to the remote repository, and reconciled by Argo CD. The application ended in a Healthy and Synced state with the active recovery Service pointing to the Green environment.
