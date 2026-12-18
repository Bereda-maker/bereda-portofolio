import { NextRequest, NextResponse } from 'next/server';
import { and, eq, ne } from 'drizzle-orm';
import { z } from 'zod';
import { mentorshipApplications } from '@/lib/schema';
import { isSameOrigin } from '@/lib/same-origin';
import { writeAuditEvent } from '@/lib/services/audit-log';

export const runtime = 'nodejs';
export const dynamic = 'force-dynamic';

const applicationSchema = z.object({
  fullName: z.string().trim().min(2).max(140), email: z.string().trim().email().max(200), country: z.string().trim().min(2).max(100), phone: z.string().trim().max(40).optional().default(''), communicationMethod: z.enum(['email', 'whatsapp', 'telegram']), category: z.enum(['technical', 'business', 'both']), topics: z.array(z.string().trim().min(1).max(120)).min(1).max(20), experienceLevel: z.enum(['beginner', 'early', 'intermediate', 'advanced']), background: z.string().trim().min(10).max(3000), githubUrl: z.string().url().max(300).optional().or(z.literal('')), portfolioUrl: z.string().url().max(300).optional().or(z.literal('')), linkedinUrl: z.string().url().max(300).optional().or(z.literal('')), goals: z.string().trim().min(10).max(3000), motivation: z.string().trim().min(10).max(3000), challenges: z.string().trim().min(10).max(3000), successDefinition: z.string().trim().min(10).max(3000), format: z.literal('one_to_one'), consent: z.literal(true),
});

export async function POST(request: NextRequest) {
  if (!isSameOrigin(request)) return NextResponse.json({ error: 'Cross-origin request rejected.' }, { status: 403 });
  const parsed = applicationSchema.safeParse(await request.json().catch(() => null));
  if (!parsed.success) return NextResponse.json({ error: parsed.error.issues[0]?.message || 'Please check the application fields.' }, { status: 400 });
  const input = parsed.data;
  try {
    const { db } = await import('@/lib/db');
    const email = input.email.toLowerCase();
    const existing = await db.select({ id: mentorshipApplications.id }).from(mentorshipApplications).where(and(eq(mentorshipApplications.email, email), ne(mentorshipApplications.status, 'rejected'))).limit(1);
    if (existing[0]) return NextResponse.json({ error: 'An application for this email is already in review. We will be in touch soon.' }, { status: 409 });
    const [application] = await db.insert(mentorshipApplications).values({ fullName: input.fullName, email, country: input.country, phone: input.phone || null, communicationMethod: input.communicationMethod, category: input.category, topics: input.topics, experienceLevel: input.experienceLevel, background: input.background, githubUrl: input.githubUrl || null, portfolioUrl: input.portfolioUrl || null, linkedinUrl: input.linkedinUrl || null, goals: input.goals, motivation: input.motivation, challenges: input.challenges, successDefinition: input.successDefinition, format: input.format }).returning({ id: mentorshipApplications.id, createdAt: mentorshipApplications.createdAt });
    await writeAuditEvent({ action: 'mentorship_application_received', entityType: 'mentorship_application', entityId: application.id, after: { category: input.category, experienceLevel: input.experienceLevel } });
    return NextResponse.json({ ok: true, applicationId: application.id, createdAt: application.createdAt }, { status: 201 });
  } catch (error) {
    console.error('[mentorship/applications]', error instanceof Error ? error.message : error);
    return NextResponse.json({ error: 'Your application could not be saved right now. Please try again.' }, { status: 503 });
  }
}
