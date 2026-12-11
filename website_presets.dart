import 'package:flutter/material.dart';

class PortalItem {
  final String name;
  final String note;
  const PortalItem(this.name, this.note);
}

class PortalCategory {
  final String name;
  final IconData icon;
  final List<PortalItem> items;
  const PortalCategory(this.name, this.icon, this.items);
}

class WebsitePresets {
  // Deliberately no guessed file-size limits. Official portal requirements
  // vary by application, recruitment notice, state and date.
  static const categories = <PortalCategory>[
    PortalCategory('Government examinations', Icons.account_balance, [
      PortalItem('SSC', 'Staff Selection Commission — photo, signature and document uploads vary by notice.'),
      PortalItem('RRB / Railway Recruitment', 'Requirements vary by recruitment notification and application stage.'),
      PortalItem('UPSC', 'Requirements vary by examination and current official instructions.'),
      PortalItem('State PSC / Government recruitment', 'Select the state and recruitment notice before applying a preset.'),
      PortalItem('Other government job applications', 'Use the exact instructions shown on the recruitment portal.'),
    ]),
    PortalCategory('Certificates and identity documents', Icons.badge_outlined, [
      PortalItem('Parivahan Sewa', 'Driving licence and vehicle services; requirements vary by service and state.'),
      PortalItem('e-Sewa / State service portals', 'Portal and service requirements vary by state.'),
      PortalItem('Aadhaar-related services', 'Use current UIDAI instructions for the specific service.'),
      PortalItem('PAN applications', 'Photo, signature and proof requirements depend on application route.'),
      PortalItem('Voter ID services', 'Use current Election Commission / state portal instructions.'),
      PortalItem('Caste certificate', 'State-specific certificate application requirements.'),
      PortalItem('Income certificate', 'State-specific certificate application requirements.'),
      PortalItem('Residence / domicile certificate', 'State-specific certificate application requirements.'),
      PortalItem('Other ID and certificate portals', 'Add the portal and exact upload rules as a custom preset.'),
    ]),
    PortalCategory('Passport and visa', Icons.flight_takeoff, [
      PortalItem('Passport Seva', 'Photo and document requirements depend on service and current instructions.'),
      PortalItem('Visa applications', 'Requirements differ by country, visa category and application centre.'),
    ]),
    PortalCategory('Education and scholarships', Icons.school_outlined, [
      PortalItem('University / college admissions', 'Requirements vary by institution and admission cycle.'),
      PortalItem('Scholarship portals', 'Requirements vary by scheme, state and application year.'),
      PortalItem('National Scholarship Portal', 'Check the current scheme-specific upload instructions.'),
    ]),
    PortalCategory('Social media', Icons.public, [
      PortalItem('Instagram', 'Use the selected post, story, reel or profile media format.'),
      PortalItem('Facebook', 'Use the selected post, story, cover or profile media format.'),
    ]),
    PortalCategory('Custom websites', Icons.language, [
      PortalItem('Add any website', 'Planned: enter a URL and save your own verified upload requirements.'),
    ]),
  ];
}
