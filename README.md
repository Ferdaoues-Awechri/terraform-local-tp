🧪 Terraform : Backend d’état partagé (local)
0️⃣ Prérequis & installations

Avant de commencer, vérifie que tu as bien installé et configuré :

Outil	Rôle	Vérification Windows PowerShell
Terraform	IaC engine	terraform --version
Docker	Conteneurs	docker --version
kind	Cluster Kubernetes local	kind --version
kubectl	CLI Kubernetes	kubectl version --client
VS Code	Éditeur	code --version

Si tu es sur WSL2, tu peux utiliser les commandes Linux.

1️⃣ Objectif du TP

Créer un backend local partagé pour stocker l’état Terraform (terraform.tfstate) dans un dossier unique.

Manipuler des ressources locales avec Terraform, ici un random_pet.

Simuler un environnement multi-utilisateur sans cloud.

2️⃣ Préparer le projet

Crée l’arborescence :

mkdir -p ~/terraform-local-tp/shared-state
cd ~/terraform-local-tp
mkdir 05-state-backend
cd 05-state-backend


Crée le fichier main.tf :

terraform {
  required_version = ">= 1.5"
  
  backend "local" {
    path = "../shared-state/terraform.tfstate"
  }
}

provider "random" {}

resource "random_pet" "demo" {
  length    = 2
  separator = "-"
}


Le backend "local" redirige l’état vers ../shared-state/terraform.tfstate.

3️⃣ Initialiser Terraform
terraform init


Terraform lit le bloc backend "local" et crée un lien vers le fichier partagé.

Si le fichier n’existe pas encore, il sera créé au premier apply.

4️⃣ Plan et Apply
terraform plan        # montre ce qui sera créé
terraform apply -auto-approve


Vérifie le résultat :

cat ../shared-state/terraform.tfstate | jq '.resources[0].instances[0].attributes.id'


Exemple de sortie : "valid-puma" → nom généré par random_pet.

5️⃣ Simuler un second utilisateur

Ouvre un nouveau terminal, navigue dans 05-state-backend et exécute :

terraform show


Le deuxième utilisateur voit exactement le même état (pet name) → pas de divergence.

6️⃣ Suppression des ressources
terraform destroy -auto-approve


Le fichier terraform.tfstate reste dans ../shared-state, mais les ressources sont vidées.

7️⃣ Concepts clés à retenir
Concept	Description
State file	JSON qui décrit les ressources gérées par Terraform
Backend	Lieu physique où l’état est stocké (local, S3, Consul…)
Local backend	Stockage sur disque local, idéal pour tests ou CI
Remote backend	Pour multi-utilisateur, lock et partage (S3 + DynamoDB, Terraform Cloud)
terraform refresh	Re-scanne la réalité pour mettre à jour l’état
8️⃣ Nettoyage final
docker system prune -f           # supprime containers/images inutilisés
kind delete cluster --name tf-lab
rm -rf ~/terraform-local-tp/


✅ Avec ce plan, tu as toutes les étapes : création du projet, backend local, apply, vérification, multi-utilisateur, destruction et nettoyage.