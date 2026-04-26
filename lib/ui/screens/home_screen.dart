import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/portfolio_provider.dart';
import '../../models/project_model.dart';
import '../../models/skill_model.dart';
import '../../models/profile_model.dart';
import '../../models/experience_model.dart';
import '../../models/hobby_model.dart';
import '../widgets/crud_forms.dart';
import 'project_detail_screen.dart';
import 'login_screen.dart';

final GlobalKey _aboutMeKey = GlobalKey();
final GlobalKey _projectsKey = GlobalKey();
final GlobalKey _skillsKey = GlobalKey();

void _scrollToSection(BuildContext context, GlobalKey key) {
  Navigator.pop(context);
  Future.delayed(const Duration(milliseconds: 300), () {
    if (key.currentContext != null) {
      Scrollable.ensureVisible(
        key.currentContext!,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    }
  });
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PortfolioProvider>(context);

    // Initial Loading State (Profile is the most important piece)
    if (provider.profile == null) {
       return const Scaffold(
         body: Center(child: CircularProgressIndicator()),
       );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Portfolio'),
        elevation: 0,
        actions: [
           if (provider.isAdminMode)
             const Padding(
               padding: EdgeInsets.symmetric(horizontal: 16.0),
               child: Center(
                 child: Text('ADMIN MODE', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
               ),
             )
        ],
      ),
      drawer: const _Sidebar(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(key: _aboutMeKey, child: _ProfileHeader(profile: provider.profile, isAdminMode: provider.isAdminMode)),
            const SizedBox(height: 16),
            
            // PROJECTS
            _SectionTitle(
              key: _projectsKey,
              title: 'Projects Showcase',
              trailing: provider.isAdminMode 
                ? IconButton(
                    icon: const Icon(Icons.add_circle, color: Colors.blue, size: 28),
                    tooltip: 'Add Project',
                    onPressed: () => showProjectForm(context, onSave: (p) => provider.addProject(p)),
                  )
                : null,
            ),
            _buildProjectList(provider),
            const SizedBox(height: 16),
            
            // SKILLS
            _SectionTitle(
              key: _skillsKey,
              title: 'Technical Skills',
              trailing: provider.isAdminMode 
                ? IconButton(
                    icon: const Icon(Icons.add_circle, color: Colors.blue, size: 28),
                    tooltip: 'Add Skill',
                    onPressed: () => showSkillForm(context, onSave: (s) => provider.addSkill(s)),
                  )
                : null,
            ),
            _buildSkillList(context, provider),
            const SizedBox(height: 16),

            // EXPERIENCES
            _SectionTitle(
              title: 'Experience & Activities',
              trailing: provider.isAdminMode 
                ? IconButton(
                    icon: const Icon(Icons.add_circle, color: Colors.blue, size: 28),
                    tooltip: 'Add Experience',
                    onPressed: () => showExperienceForm(context, onSave: (e) => provider.addExperience(e)),
                  )
                : null,
            ),
            _buildExperienceList(provider),
            const SizedBox(height: 16),

            // HOBBIES
            _SectionTitle(
              title: 'Hobbies & Interests',
              trailing: provider.isAdminMode 
                ? IconButton(
                    icon: const Icon(Icons.add_circle, color: Colors.blue, size: 28),
                    tooltip: 'Add Hobby',
                    onPressed: () => showHobbyForm(context, onSave: (h) => provider.addHobby(h)),
                  )
                : null,
            ),
            _buildHobbyList(provider),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectList(PortfolioProvider provider) {
    if (provider.projects.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24.0),
        child: Center(child: Text('No Projects Available')),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.projects.length,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      itemBuilder: (context, index) {
        final project = provider.projects[index];
        return _ProjectCard(project: project);
      },
    );
  }

  Widget _buildSkillList(BuildContext context, PortfolioProvider provider) {
    if (provider.skills.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24.0),
        child: Center(child: Text('No Skills Available')),
      );
    }

    final Map<String, List<Skill>> categorizedSkills = {};
    for (var skill in provider.skills) {
      String category = skill.category.trim();
      if (category.isEmpty) category = 'Others';
      if (!categorizedSkills.containsKey(category)) {
        categorizedSkills[category] = [];
      }
      categorizedSkills[category]!.add(skill);
    }

    final categories = ['Languages', 'Frameworks', 'Others'];
    final existingCategories = categorizedSkills.keys.toList()
      ..sort((a, b) {
        int indexA = categories.indexOf(a);
        int indexB = categories.indexOf(b);
        if (indexA == -1) indexA = 99;
        if (indexB == -1) indexB = 99;
        if (indexA == indexB) return a.compareTo(b);
        return indexA.compareTo(indexB);
      });

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: existingCategories.map((category) {
          final skills = categorizedSkills[category]!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 4.0),
                child: Text(
                  category,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).primaryColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Wrap(
                spacing: 12.0,
                runSpacing: 12.0,
                children: skills.map((skill) => _SkillChip(skill: skill)).toList(),
              ),
              const SizedBox(height: 8),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildExperienceList(PortfolioProvider provider) {
    if (provider.experiences.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24.0),
        child: Center(child: Text('No Experiences Available')),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.experiences.length,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      itemBuilder: (context, index) {
        final exp = provider.experiences[index];
        return _ExperienceCard(experience: exp);
      },
    );
  }

  Widget _buildHobbyList(PortfolioProvider provider) {
    if (provider.hobbies.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24.0),
        child: Center(child: Text('No Hobbies Available')),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.hobbies.length,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      itemBuilder: (context, index) {
        final hobby = provider.hobbies[index];
        return _HobbyCard(hobby: hobby);
      },
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PortfolioProvider>(context);
    final profile = provider.profile;

    return Drawer(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(30)),
      ),
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                UserAccountsDrawerHeader(
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    image: const DecorationImage(
                      image: NetworkImage('https://images.unsplash.com/photo-1550439062-609e1531270e?ixlib=rb-1.2.1&auto=format&fit=crop&w=1000&q=80'),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(Colors.black54, BlendMode.darken),
                    ),
                  ),
                  accountName: Text(profile?.name ?? 'Loading...', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
                  accountEmail: Text(profile?.email ?? '', style: const TextStyle(color: Colors.white70)),
                  currentAccountPicture: CircleAvatar(
                    backgroundColor: Colors.white,
                    backgroundImage: (profile != null && profile.profileImageUrl.isNotEmpty)
                            ? NetworkImage(profile.profileImageUrl)
                            : null,
                    child: (profile == null || profile.profileImageUrl.isEmpty)
                         ? const Icon(Icons.person, size: 40, color: Color(0xFF1A237E))
                         : null,
                  ),
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.blueAccent.withOpacity(0.1), shape: BoxShape.circle),
                    child: const Icon(Icons.person, color: Colors.blueAccent)
                  ),
                  title: const Text('About Me', style: TextStyle(fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                  onTap: () => _scrollToSection(context, _aboutMeKey),
                ),
                const SizedBox(height: 4),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.deepPurpleAccent.withOpacity(0.1), shape: BoxShape.circle),
                    child: const Icon(Icons.code, color: Colors.deepPurpleAccent)
                  ),
                  title: const Text('Projects', style: TextStyle(fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                  onTap: () => _scrollToSection(context, _projectsKey),
                ),
                const SizedBox(height: 4),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), shape: BoxShape.circle),
                    child: const Icon(Icons.star, color: Colors.orange)
                  ),
                  title: const Text('Skills', style: TextStyle(fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                  onTap: () => _scrollToSection(context, _skillsKey),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                  child: Divider(),
                ),
                // Admin CMS Toggle
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: provider.isAdminMode ? Colors.red.withOpacity(0.1) : Colors.grey.withOpacity(0.1), 
                      shape: BoxShape.circle
                    ),
                    child: Icon(provider.isAdminMode ? Icons.admin_panel_settings : Icons.security, 
                                color: provider.isAdminMode ? Colors.red : Colors.grey)
                  ),
                  title: Text(provider.isAdminMode ? 'Exit Admin Mode' : 'Enter Admin Mode',
                              style: TextStyle(fontWeight: FontWeight.bold, color: provider.isAdminMode ? Colors.red : Colors.black87)),
                  subtitle: const Text('เปิดเพื่อแก้ไขข้อมูลในหน้าแอป', style: TextStyle(fontSize: 12)),
                  onTap: () {
                    if (provider.isAdminMode) {
                      provider.exitAdminMode();
                      Navigator.pop(context); // ปิด Drawer
                    } else {
                      Navigator.pop(context); // ปิด Drawer
                      // พาพุ่งตรงไปหน้าจอ Login สวยๆ 
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginScreen()),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final Profile? profile;
  final bool isAdminMode;

  const _ProfileHeader({Key? key, this.profile, required this.isAdminMode}) : super(key: key);

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url)) {
      debugPrint('Could not launch $urlString');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (profile == null) return const SizedBox();

    return Container(
      padding: const EdgeInsets.only(top: 16.0, bottom: 24.0, left: 24.0, right: 24.0),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          if (isAdminMode)
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                icon: const Icon(Icons.edit, color: Colors.white),
                tooltip: 'Edit Profile',
                onPressed: () {
                  showProfileForm(context, profile!, (p) {
                    Provider.of<PortfolioProvider>(context, listen: false).updateProfile(p);
                  });
                },
              ),
            ),
          
          CircleAvatar(
            radius: 50,
            backgroundImage: profile!.profileImageUrl.isNotEmpty ? NetworkImage(profile!.profileImageUrl) : null,
            backgroundColor: Colors.white,
            child: profile!.profileImageUrl.isEmpty ? const Icon(Icons.person, size: 50, color: Colors.grey) : null,
          ),
          const SizedBox(height: 16),
          Text(
            profile!.name,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            profile!.headline,
            style: const TextStyle(fontSize: 16, color: Colors.white70),
          ),
          const SizedBox(height: 16),
          Text(
            profile!.bio,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
          const SizedBox(height: 16),
          if (profile!.email.isNotEmpty)
            InkWell(
              onTap: () => _launchUrl('mailto:${profile!.email}'),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.email, color: Colors.white70, size: 20),
                    const SizedBox(width: 8),
                    Text(profile!.email, style: const TextStyle(color: Colors.white70, decoration: TextDecoration.underline)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
               if (profile!.githubUrl.isNotEmpty)
                  IconButton(
                     icon: const Icon(Icons.code, color: Colors.white),
                     tooltip: 'GitHub',
                     onPressed: () => _launchUrl(profile!.githubUrl),
                  ),
            ],
          )
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const _SectionTitle({Key? key, required this.title, this.trailing}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------------------------------
// CARDS สำหรับแสดงผลลิสต์ข้อมูลจาก DB (พร้อมปุ่ม Edit/Delete ของแอดมิน)
// ----------------------------------------------------------------------------------------

class _ExperienceCard extends StatelessWidget {
  final Experience experience;

  const _ExperienceCard({Key? key, required this.experience}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PortfolioProvider>(context, listen: false);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (provider.isAdminMode)
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF5F5F5),
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.orange),
                    tooltip: 'Edit',
                    onPressed: () => showExperienceForm(context, existingExp: experience, onSave: (e) => provider.updateExperience(e)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    tooltip: 'Delete',
                    onPressed: () => _confirmDelete(context, () => provider.deleteExperience(experience.id)),
                  ),
                ],
              ),
            ),
          if (experience.imageUrl.isNotEmpty)
            Image.network(
              experience.imageUrl,
              width: double.infinity,
              fit: BoxFit.fitWidth,
            ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            leading: experience.imageUrl.isEmpty 
               ? Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.brown.withOpacity(0.15), shape: BoxShape.circle),
                  child: const Icon(Icons.work, color: Colors.brown),
                 ) 
               : null,
            title: Text(experience.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                experience.description,
                style: TextStyle(color: Colors.grey[700], height: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HobbyCard extends StatelessWidget {
  final Hobby hobby;

  const _HobbyCard({Key? key, required this.hobby}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PortfolioProvider>(context, listen: false);

    bool isHttp = hobby.imageUrl.startsWith('http');
    bool isEmoji = hobby.imageUrl.isNotEmpty && !isHttp && hobby.imageUrl.runes.length <= 4; 

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (provider.isAdminMode)
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF5F5F5),
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.orange),
                    tooltip: 'Edit',
                    onPressed: () => showHobbyForm(context, existingHobby: hobby, onSave: (h) => provider.updateHobby(h)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    tooltip: 'Delete',
                    onPressed: () => _confirmDelete(context, () => provider.deleteHobby(hobby.id)),
                  ),
                ],
              ),
            ),
          if (isHttp)
            Image.network(
              hobby.imageUrl,
              width: double.infinity,
              fit: BoxFit.fitWidth,
            ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            leading: isEmoji
               ? Text(hobby.imageUrl, style: const TextStyle(fontSize: 32))
               : Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: Colors.orange.withOpacity(0.15), shape: BoxShape.circle),
                  child: const Icon(Icons.star, color: Colors.orange),
                 ),
            title: Text(hobby.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                hobby.description,
                style: TextStyle(color: Colors.grey[700], height: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final Project project;

  const _ProjectCard({Key? key, required this.project}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PortfolioProvider>(context, listen: false);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 16.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProjectDetailScreen(project: project),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (provider.isAdminMode)
              Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.orange),
                      tooltip: 'Edit',
                      onPressed: () => showProjectForm(context, existingProject: project, onSave: (p) => provider.updateProject(p)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      tooltip: 'Delete',
                      onPressed: () => _confirmDelete(context, () => provider.deleteProject(project.id)),
                    ),
                  ],
                ),
              ),
            ClipRRect(
              borderRadius: provider.isAdminMode 
                  ? BorderRadius.zero 
                  : const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.network(
                project.imageUrl.isNotEmpty ? project.imageUrl : 'https://via.placeholder.com/600x300.png?text=No+Image',
                width: double.infinity,
                fit: BoxFit.fitWidth,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(project.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Text(
                          project.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 12),
                        if (project.techStack.isNotEmpty)
                          Wrap(
                            spacing: 8.0,
                            runSpacing: 8.0,
                            children: project.techStack
                                .take(3)
                                .map((tech) => Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                         color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                         borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        tech,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Theme.of(context).colorScheme.primary,
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _SkillChip extends StatelessWidget {
  final Skill skill;

  const _SkillChip({Key? key, required this.skill}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PortfolioProvider>(context, listen: false);
    final primaryColor = Theme.of(context).primaryColor;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: provider.isAdminMode
              ? () {
                  _showAdminActions(context, provider);
                }
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryColor.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getIconForCategory(skill.category),
                    size: 18,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  skill.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: primaryColor,
                  ),
                ),
                if (provider.isAdminMode) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.edit, size: 12, color: Colors.orange),
                  ),
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getIconForCategory(String category) {
    final lowerCategory = category.toLowerCase();
    if (lowerCategory.contains('language')) {
      return Icons.code;
    } else if (lowerCategory.contains('framework')) {
      return Icons.layers;
    } else if (lowerCategory.contains('tool')) {
      return Icons.build;
    } else if (lowerCategory.contains('data') || lowerCategory.contains('database')) {
      return Icons.storage;
    } else if (lowerCategory.contains('cloud')) {
      return Icons.cloud;
    }
    return Icons.memory;
  }

  void _showAdminActions(BuildContext context, PortfolioProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                height: 4,
                width: 40,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                'Manage Skill: ${skill.name}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.orange.withOpacity(0.1), shape: BoxShape.circle),
                  child: const Icon(Icons.edit, color: Colors.orange),
                ),
                title: const Text('Edit Skill'),
                onTap: () {
                  Navigator.pop(context);
                  showSkillForm(context, existingSkill: skill, onSave: (s) => provider.updateSkill(s));
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
                  child: const Icon(Icons.delete, color: Colors.red),
                ),
                title: const Text('Delete Skill'),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDelete(context, () => provider.deleteSkill(skill.id));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _confirmDelete(BuildContext context, VoidCallback onDelete) async {
  final bool? confirm = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text('ยืนยันการลบ', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('คุณแน่ใจหรือไม่ที่จะลบรายการนี้? การกระทำนี้ไม่สามารถย้อนกลับได้'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('ยกเลิก', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('ลบ', style: TextStyle(color: Colors.white)),
          ),
        ],
      );
    },
  );

  if (confirm == true) {
    onDelete();
  }
}
