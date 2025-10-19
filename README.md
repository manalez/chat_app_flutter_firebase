# 💬 Chat App Flutter + Firebase  
### Compte rendu du TP — Réalisé par **Manal EZ-ZAHER**

---

## 🎯 Objectif du TP

L’objectif de ce TP est de **développer une application de messagerie instantanée** en utilisant **Flutter** et **Firebase**.  
L’application permet aux utilisateurs de :
- s’authentifier via email et mot de passe,  
- gérer leur profil (photo, nom, bio),  
- consulter la liste des utilisateurs inscrits,  
- échanger des messages en temps réel,  
- supprimer leurs messages,  
- et tester l’envoi d’images (upload fonctionnel, affichage non supporté sur Web).

---

## 🧩 Technologies utilisées

| Technologie | Description |
|--------------|-------------|
| **Flutter** | Framework de développement multiplateforme |
| **Dart** | Langage de programmation utilisé par Flutter |
| **Firebase Authentication** | Gestion de l’inscription et de la connexion |
| **Cloud Firestore** | Base de données NoSQL en temps réel |
| **Firebase Storage** | Stockage des fichiers (images) |
| **Image Picker** | Sélection d’images depuis la galerie |
| **Shared Preferences** | Sauvegarde locale de la session utilisateur |

---

## 🧱 Architecture du projet

```
lib/
├── main.dart
├── models/
│   └── user_model.dart
├── view/
│   ├── login_page.dart
│   ├── register_page.dart
│   ├── profile_page.dart
│   ├── user_list_page.dart
│   └── chat_page.dart
├── viewmodel/
│   └── chat_viewmodel.dart
└── services/
    └── auth_service.dart
```

Chaque couche est séparée pour faciliter la maintenance :
- `view/` → contient les interfaces utilisateur (UI)
- `viewmodel/` → contient la logique métier et les interactions Firebase
- `models/` → définit les structures de données
- `services/` → gère les appels Firebase (authentification, stockage…)

---

## 🧠 Fonctionnalités principales

### 🔹 Authentification
- Inscription et connexion via **FirebaseAuth**
- Validation des champs
- Gestion des erreurs (email déjà utilisé, mauvais mot de passe…)

### 🔹 Liste des utilisateurs
- Lecture en temps réel des utilisateurs depuis **Firestore**
- Affichage du **nom**, de l’**email** et de l’**avatar**

### 🔹 Profil utilisateur
- Modification du **nom d’affichage** et de la **bio**
- Changement de **photo de profil**
- Stockage des infos dans Firestore (collection `users`)

### 🔹 Chat en temps réel
- Envoi et réception instantanée de messages via **Cloud Firestore**
- Envoi de **texte** ✅  
- Envoi d’**images** (upload OK sur Firebase Storage, affichage non pris en charge sur Flutter Web) ⚠️  
- **Suppression** de message (avec suppression de l’image du storage si applicable)

---

## 🧾 Structure Firebase

### Firestore
```
users (collection)
 └── {userId}
      ├── displayName: "manal"
      ├── email: "manal@gmail.com"
      ├── bio: "Salut tout le monde"
      └── avatarUrl: "..."

chats (collection)
 └── {chatId}
      └── messages (subcollection)
           ├── senderId: "uid1"
           ├── receiverId: "uid2"
           ├── text: "Bonjour"
           ├── imageUrl: ""
           └── timestamp: (serverTimestamp)
```


## ✅ Conclusion

Ce TP a permis de comprendre :
- la communication entre **Flutter** et **Firebase**,  
- la **gestion des utilisateurs**,  
- la **synchronisation en temps réel** avec **Firestore**,  
- et la **séparation claire de la logique et de la présentation**.

Malgré une petite limite sur l’envoi d’images côté Web,  
le projet est **fonctionnel, complet et bien structuré**.  

---

**👩‍💻 Réalisé par : Manal EZ-ZAHER**  
*Université / Année universitaire 2025 — TP Flutter & Firebase*
