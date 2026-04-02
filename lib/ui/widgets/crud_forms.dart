import 'package:flutter/material.dart';
import '../../models/profile_model.dart';
import '../../models/project_model.dart';
import '../../models/skill_model.dart';
import '../../models/experience_model.dart';
import '../../models/hobby_model.dart';

// Profile Form Dialog
void showProfileForm(BuildContext context, Profile currentProfile, Function(Profile) onSave) {
  final nameCtrl = TextEditingController(text: currentProfile.name);
  final headlineCtrl = TextEditingController(text: currentProfile.headline);
  final bioCtrl = TextEditingController(text: currentProfile.bio);
  final emailCtrl = TextEditingController(text: currentProfile.email);
  final imageUrlCtrl = TextEditingController(text: currentProfile.profileImageUrl);
  final githubCtrl = TextEditingController(text: currentProfile.githubUrl);

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('📝 Edit Profile'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: headlineCtrl, decoration: const InputDecoration(labelText: 'Headline / Role')),
            TextField(controller: bioCtrl, decoration: const InputDecoration(labelText: 'Bio'), maxLines: 3),
            TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email Address')),
            TextField(controller: imageUrlCtrl, decoration: const InputDecoration(labelText: 'Profile Image URL')),
            TextField(controller: githubCtrl, decoration: const InputDecoration(labelText: 'GitHub URL')),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            onSave(Profile(
              name: nameCtrl.text,
              headline: headlineCtrl.text,
              bio: bioCtrl.text,
              email: emailCtrl.text,
              profileImageUrl: imageUrlCtrl.text,
              githubUrl: githubCtrl.text,
            ));
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

// Project Form Dialog
void showProjectForm(BuildContext context, {Project? existingProject, required Function(Project) onSave}) {
  final titleCtrl = TextEditingController(text: existingProject?.title ?? '');
  final descCtrl = TextEditingController(text: existingProject?.description ?? '');
  final imageUrlCtrl = TextEditingController(text: existingProject?.imageUrl ?? '');
  final githubCtrl = TextEditingController(text: existingProject?.githubUrl ?? '');
  final liveCtrl = TextEditingController(text: existingProject?.liveUrl ?? '');
  final techCtrl = TextEditingController(text: existingProject?.techStack.join(', ') ?? ''); 

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(existingProject == null ? '✨ Add New Project' : '✏️ Edit Project'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
            TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description'), maxLines: 3),
            TextField(controller: imageUrlCtrl, decoration: const InputDecoration(labelText: 'Image URL')),
            TextField(
              controller: techCtrl, 
              decoration: const InputDecoration(labelText: 'Tech Stack', helperText: 'Separate with commas (e.g. Flutter, Firebase)')
            ),
            TextField(controller: githubCtrl, decoration: const InputDecoration(labelText: 'GitHub URL')),
            TextField(controller: liveCtrl, decoration: const InputDecoration(labelText: 'Live Demo URL')),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            onSave(Project(
              id: existingProject?.id ?? '', 
              title: titleCtrl.text,
              description: descCtrl.text,
              imageUrl: imageUrlCtrl.text,
              techStack: techCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
              githubUrl: githubCtrl.text,
              liveUrl: liveCtrl.text,
            ));
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

// Skill Form Dialog
void showSkillForm(BuildContext context, {Skill? existingSkill, required Function(Skill) onSave}) {
  final nameCtrl = TextEditingController(text: existingSkill?.name ?? '');
  final categoryCtrl = TextEditingController(text: existingSkill?.category ?? '');
  final proficiencyCtrl = TextEditingController(text: existingSkill?.proficiencyLevel.toString() ?? '80');

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(existingSkill == null ? '✨ Add Skill' : '✏️ Edit Skill'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Skill Name (e.g. Flutter)')),
            TextField(controller: categoryCtrl, decoration: const InputDecoration(labelText: 'Category (e.g. Programming, Tools)')),
            TextField(
              controller: proficiencyCtrl, 
              decoration: const InputDecoration(labelText: 'Proficiency Level (0-100)'), 
              keyboardType: TextInputType.number
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            onSave(Skill(
              id: existingSkill?.id ?? '',
              name: nameCtrl.text,
              category: categoryCtrl.text,
              proficiencyLevel: int.tryParse(proficiencyCtrl.text) ?? 50,
            ));
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

// Experience Form Dialog
void showExperienceForm(BuildContext context, {Experience? existingExp, required Function(Experience) onSave}) {
  final titleCtrl = TextEditingController(text: existingExp?.title ?? '');
  final descCtrl = TextEditingController(text: existingExp?.description ?? '');
  final imageUrlCtrl = TextEditingController(text: existingExp?.imageUrl ?? '');

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(existingExp == null ? '✨ Add Experience' : '✏️ Edit Experience'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Role / Title (e.g. Barista)')),
            TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description / Duties'), maxLines: 3),
            TextField(controller: imageUrlCtrl, decoration: const InputDecoration(labelText: 'Image URL (Optional)')),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            onSave(Experience(
              id: existingExp?.id ?? '',
              title: titleCtrl.text,
              description: descCtrl.text,
              imageUrl: imageUrlCtrl.text,
            ));
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

// ... existing imports and other Dialog functions ...
// Hobby Form Dialog
void showHobbyForm(BuildContext context, {Hobby? existingHobby, required Function(Hobby) onSave}) {
  final nameCtrl = TextEditingController(text: existingHobby?.name ?? '');
  final descCtrl = TextEditingController(text: existingHobby?.description ?? '');
  final imageUrlCtrl = TextEditingController(text: existingHobby?.imageUrl ?? '');

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(existingHobby == null ? '✨ Add Hobby' : '✏️ Edit Hobby'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Hobby Name (e.g. Guitar)')),
            TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description')),
            TextField(controller: imageUrlCtrl, decoration: const InputDecoration(labelText: 'Image URL or Emoji (Optional)')),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            onSave(Hobby(
              id: existingHobby?.id ?? '',
              name: nameCtrl.text,
              description: descCtrl.text,
              imageUrl: imageUrlCtrl.text,
            ));
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

// Admin Login Form has been moved to lib/ui/screens/login_screen.dart
