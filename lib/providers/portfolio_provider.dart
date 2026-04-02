import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/project_model.dart';
import '../models/skill_model.dart';
import '../models/profile_model.dart';
import '../models/experience_model.dart';
import '../models/hobby_model.dart';

class PortfolioProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Profile? _profile;
  List<Project> _projects = [];
  List<Skill> _skills = [];
  List<Experience> _experiences = [];
  List<Hobby> _hobbies = [];

  bool _isAdminMode = false;

  Profile? get profile => _profile;
  List<Project> get projects => _projects;
  List<Skill> get skills => _skills;
  List<Experience> get experiences => _experiences;
  List<Hobby> get hobbies => _hobbies;
  bool get isAdminMode => _isAdminMode;

  PortfolioProvider() {
    _fetchProfile();
    _fetchProjects();
    _fetchSkills();
    _fetchExperiences();
    _fetchHobbies();
  }

  void exitAdminMode() {
    _isAdminMode = false;
    notifyListeners();
  }

  // --- LOGIN LOGIC ---
  Future<bool> loginAdmin(String username, String password) async {
    try {
      final doc = await _firestore.collection('settings').doc('admin').get();
      if (doc.exists) {
        final data = doc.data()!;
        // ตรวจสอบกับข้อมูลใน Firebase
        if (data['username'] == username && data['password'] == password) {
          _isAdminMode = true;
          notifyListeners();
          return true; // ล็อกอินสำเร็จ
        }
      }
    } catch (e) {
      debugPrint('Admin Login Error: $e');
    }
    return false; // เกิดข้อผิดพลาด หรือรหัสไม่ถูกต้อง
  }

  // --- READ DATA (Real-time Listeners) ---
  void _fetchProfile() {
    _firestore.collection('profile').doc('my_profile').snapshots().listen((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        _profile = Profile.fromMap(snapshot.data()!);
        notifyListeners();
      }
    });
  }

  void _fetchProjects() {
    _firestore.collection('projects').snapshots().listen((snapshot) {
      _projects = snapshot.docs.map((doc) => Project.fromMap(doc.data(), doc.id)).toList();
      notifyListeners();
    });
  }

  void _fetchSkills() {
    _firestore.collection('skills').snapshots().listen((snapshot) {
      _skills = snapshot.docs.map((doc) => Skill.fromMap(doc.data(), doc.id)).toList();
      notifyListeners();
    });
  }

  void _fetchExperiences() {
    _firestore.collection('experiences').snapshots().listen((snapshot) {
      _experiences = snapshot.docs.map((doc) => Experience.fromMap(doc.data(), doc.id)).toList();
      notifyListeners();
    });
  }

  void _fetchHobbies() {
    _firestore.collection('hobbies').snapshots().listen((snapshot) {
      _hobbies = snapshot.docs.map((doc) => Hobby.fromMap(doc.data(), doc.id)).toList();
      notifyListeners();
    });
  }

  // --- WRITE DATA (Admin CRUD Operations) ---
  
  // Profile
  Future<void> updateProfile(Profile newProfile) async {
    await _firestore.collection('profile').doc('my_profile').set(newProfile.toMap());
  }

  // Projects
  Future<void> addProject(Project project) async {
    await _firestore.collection('projects').add(project.toMap());
  }
  Future<void> updateProject(Project project) async {
    await _firestore.collection('projects').doc(project.id).update(project.toMap());
  }
  Future<void> deleteProject(String id) async {
    await _firestore.collection('projects').doc(id).delete();
  }

  // Skills
  Future<void> addSkill(Skill skill) async {
    await _firestore.collection('skills').add(skill.toMap());
  }
  Future<void> updateSkill(Skill skill) async {
    await _firestore.collection('skills').doc(skill.id).update(skill.toMap());
  }
  Future<void> deleteSkill(String id) async {
    await _firestore.collection('skills').doc(id).delete();
  }

  // Experiences
  Future<void> addExperience(Experience exp) async {
    await _firestore.collection('experiences').add(exp.toMap());
  }
  Future<void> updateExperience(Experience exp) async {
    await _firestore.collection('experiences').doc(exp.id).update(exp.toMap());
  }
  Future<void> deleteExperience(String id) async {
    await _firestore.collection('experiences').doc(id).delete();
  }

  // Hobbies
  Future<void> addHobby(Hobby hobby) async {
    await _firestore.collection('hobbies').add(hobby.toMap());
  }
  Future<void> updateHobby(Hobby hobby) async {
    await _firestore.collection('hobbies').doc(hobby.id).update(hobby.toMap());
  }
  Future<void> deleteHobby(String id) async {
    await _firestore.collection('hobbies').doc(id).delete();
  }
}
