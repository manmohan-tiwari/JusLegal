import 'package:flutter/material.dart';

class LandingCapability {
  final String title;
  final String scope;
  final String summary;
  final String detailLabel;
  final String detailValue;
  final IconData icon;

  const LandingCapability({
    required this.title,
    required this.scope,
    required this.summary,
    required this.detailLabel,
    required this.detailValue,
    required this.icon,
  });
}

class CivicAccessPoint {
  final String title;
  final String description;

  const CivicAccessPoint({
    required this.title,
    required this.description,
  });
}

class DocketSpecimenField {
  final String label;
  final String value;

  const DocketSpecimenField({
    required this.label,
    required this.value,
  });
}

class LandingContent {
  static const String brandName = 'JusLegal';
  static const String tagline = 'Know Your Rights. Take Action.';
  static const String heroSummary =
      'AI-powered legal clarity and document drafting for Indian citizens — '
      'from consumer disputes and RTI filings to reviewing contracts before you sign.';

  static const String ctaLabel = 'Start Your Case Review';
  static const String ctaHelper =
      'Sign in with email, mobile, Google, or continue as a guest.';

  static const List<String> heroStatutes = [
    'Consumer Protection Act, 2019',
    'Right to Information Act, 2005',
    'RERA, Tenancy & Banking Ombudsman',
  ];

  static const List<DocketSpecimenField> caseBriefFields = [
    DocketSpecimenField(
      label: 'Dispute Matter',
      value: 'Refusal of refund for defective appliance purchased online',
    ),
    DocketSpecimenField(
      label: 'Applicable Statute',
      value: 'Consumer Protection Act, 2019 — Sec. 2(11) & Sec. 35',
    ),
    DocketSpecimenField(
      label: 'Competent Forum',
      value: 'District Consumer Disputes Redressal Commission (e-Daakhil)',
    ),
    DocketSpecimenField(
      label: 'Recommended Action',
      value: 'Issue 15-day formal Legal Notice with invoice & complaint ID',
    ),
  ];

  static const List<DocketSpecimenField> rtiDraftFields = [
    DocketSpecimenField(
      label: 'Filing Type',
      value: 'Application under Section 6(1), Right to Information Act, 2005',
    ),
    DocketSpecimenField(
      label: 'Addressed To',
      value: 'Central / State Public Information Officer (PIO)',
    ),
    DocketSpecimenField(
      label: 'Particulars Requested',
      value: 'Certified inspection records, file notings & statutory timeline',
    ),
    DocketSpecimenField(
      label: 'Export Format',
      value: 'Formatted PDF ready for print, post, or RTI Online portal',
    ),
  ];

  static const List<LandingCapability> primaryCapabilities = [
    LandingCapability(
      title: 'Case Analysis',
      scope: 'Structured dispute breakdown',
      summary:
          'Describe an everyday dispute — UPI fraud, builder delay, withheld salary, '
          'or a refused e-commerce refund — and get the exact Indian statutes involved, '
          'your rights, required evidence, and a step-by-step action plan.',
      detailLabel: 'Sample output',
      detailValue:
          'Identifies Consumer Protection Act 2019 remedies, National Consumer Helpline '
          '(1915), or 1930 Cyber Crime escalation based on your facts.',
      icon: Icons.account_balance_outlined,
    ),
    LandingCapability(
      title: 'AI Chatbot',
      scope: 'Multi-turn legal guidance',
      summary:
          'Ask follow-up questions in plain English or Hindi. The assistant retains '
          'the facts of your case across turns so you can clarify jurisdiction, deadlines, '
          'and practical next steps without starting over.',
      detailLabel: 'Context retained',
      detailValue:
          'Remembers parties, transaction dates, amounts, and prior replies inside '
          'your saved case conversation.',
      icon: Icons.forum_outlined,
    ),
  ];

  static const List<LandingCapability> ledgerCapabilities = [
    LandingCapability(
      title: 'Legal Advice',
      scope: 'Indian statutory guidance',
      summary:
          'Understand where you stand under Indian consumer, tenancy, employment, '
          'banking, and citizen-service laws before spending money on consultations.',
      detailLabel: 'Coverage',
      detailValue:
          '14 everyday dispute areas including e-commerce, UPI fraud, RERA, insurance, and utilities.',
      icon: Icons.gavel_outlined,
    ),
    LandingCapability(
      title: 'Legal Terms Dictionary',
      scope: 'Plain-language definitions',
      summary:
          'Look up unfamiliar court, contract, and procedural phrases without getting '
          'lost in dense Bare Act terminology.',
      detailLabel: 'Example entry',
      detailValue:
          'Caveat (Sec. 148A CPC) — A formal notice asking a court not to pass an order '
          'against you without hearing your side first.',
      icon: Icons.menu_book_outlined,
    ),
    LandingCapability(
      title: 'Document Review',
      scope: 'PDF, DOCX & image upload',
      summary:
          'Upload a rent agreement, job offer, loan terms, or legal notice to spot '
          'one-sided clauses, hidden penalties, and missing protections before you sign.',
      detailLabel: 'What it flags',
      detailValue:
          'Unfair lock-in periods, unilateral termination clauses, indemnity traps, and missing notice periods.',
      icon: Icons.fact_check_outlined,
    ),
    LandingCapability(
      title: 'Legal Writing Assistance',
      scope: 'Guided drafting & PDF export',
      summary:
          'Build properly structured Indian legal drafts section by section — from '
          'formal legal notices and demand letters to rent agreements and affidavits.',
      detailLabel: 'Included drafts',
      detailValue:
          'Legal Notice, Demand Letter, Cease & Desist, Rent Agreement, Affidavit, Power of Attorney.',
      icon: Icons.edit_document,
    ),
    LandingCapability(
      title: 'Government Form Creation',
      scope: 'Civic & commission filings',
      summary:
          'Prepare structured civic applications with the statutory fields authorities '
          'expect, ready to review, print, or save as a clean PDF.',
      detailLabel: 'Ready-to-structure forms',
      detailValue:
          'Right to Information (RTI) Applications, Consumer Court Complaints, and Police Complaints.',
      icon: Icons.assignment_outlined,
    ),
  ];

  static const List<CivicAccessPoint> civicAccessPoints = [
    CivicAccessPoint(
      title: 'Clarity before expensive counsel',
      description:
          'Most everyday disputes — a withheld deposit, a denied insurance claim, or a '
          'delayed refund — go unresolved because initial legal clarity feels inaccessible.',
    ),
    CivicAccessPoint(
      title: 'Out of legalese, into your language',
      description:
          'Statutes and court notices are written for lawyers. JusLegal translates rights '
          'and legal terms into straightforward guidance in English and Hindi.',
    ),
    CivicAccessPoint(
      title: 'From understanding to an actual filing',
      description:
          'Instead of leaving you with vague advice, it helps you organize evidence, '
          'identify the right commission or ombudsman, and draft the notice or RTI.',
    ),
  ];
}
