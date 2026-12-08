import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolioph/data/models/user_model.dart';
import 'package:portfolioph/data/models/education_model.dart';
import 'package:portfolioph/data/models/student_skills_model.dart';
import 'package:portfolioph/services/resume_pdf_generator.dart';
import 'package:portfolioph/services/student_portfolio_pdf_generator.dart';

void main() {
  const student = UserModel(
    id: 1,
    username: 'student',
    email: 'student@example.com',
    passwordHash: 'not-exported',
    fullName: 'Juan Dela Cruz',
    createdAt: '2026-01-01',
    updatedAt: '2026-01-01',
  );
  final education = [
    const EducationModel(
      userId: 1,
      institution: 'University',
      degree: 'BS',
      fieldOfStudy: 'IT',
      createdAt: '2026-01-01',
      updatedAt: '2026-01-01',
    ),
  ];
  final skills = [
    const StudentSkillsModel(
      studentId: 1,
      skillName: 'Flutter',
      category: 'Programming',
      dateAdded: '2026-01-01',
      createdAt: '2026-01-01',
      updatedAt: '2026-01-01',
    ),
  ];
  for (final layout in ResumeLayoutType.values) {
    test(
      '$layout resume produces a complete PDF with real profile data',
      () async {
        final bytes = await ResumePdfGenerator().generate(
          student: student,
          skills: skills,
          experience: [],
          education: education,
          certifications: [],
          layoutType: layout,
        );
        expect(utf8.decode(bytes.take(5).toList()), '%PDF-');
        expect(latin1.decode(bytes), contains('%%EOF'));
        expect(bytes.length, greaterThan(500));
        expect(latin1.decode(bytes), isNot(contains('not-exported')));
      },
    );
  }
  test(
    'academic portfolio generates a valid document for an empty profile',
    () async {
      final bytes = await StudentPortfolioPdfGenerator().generate(
        student: student,
        reflections: [],
        skills: [],
        education: [],
        experience: [],
        essays: [],
        achievements: [],
        certifications: [],
      );
      expect(utf8.decode(bytes.take(5).toList()), '%PDF-');
      expect(latin1.decode(bytes), contains('%%EOF'));
    },
  );
}
