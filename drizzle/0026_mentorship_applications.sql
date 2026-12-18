CREATE TABLE IF NOT EXISTS "mentorship_topics" (
  "id" serial PRIMARY KEY NOT NULL,
  "category" text NOT NULL,
  "title" text NOT NULL,
  "description" text NOT NULL,
  "audience" text DEFAULT 'Curious builders' NOT NULL,
  "outcome" text DEFAULT 'A practical next step' NOT NULL,
  "is_active" boolean DEFAULT true NOT NULL,
  "sort_order" integer DEFAULT 0 NOT NULL,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "mentorship_topics_category_order_idx" ON "mentorship_topics" USING btree ("category", "sort_order");
--> statement-breakpoint
CREATE TABLE IF NOT EXISTS "mentorship_applications" (
  "id" serial PRIMARY KEY NOT NULL,
  "full_name" text NOT NULL,
  "email" text NOT NULL,
  "country" text NOT NULL,
  "phone" text,
  "communication_method" text NOT NULL,
  "category" text NOT NULL,
  "topics" text[] DEFAULT '{}' NOT NULL,
  "experience_level" text NOT NULL,
  "background" text NOT NULL,
  "github_url" text,
  "portfolio_url" text,
  "linkedin_url" text,
  "goals" text NOT NULL,
  "motivation" text NOT NULL,
  "challenges" text NOT NULL,
  "success_definition" text NOT NULL,
  "format" text DEFAULT 'one_to_one' NOT NULL,
  "status" text DEFAULT 'pending' NOT NULL,
  "private_notes" text,
  "created_at" timestamp with time zone DEFAULT now() NOT NULL,
  "updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "mentorship_applications_email_idx" ON "mentorship_applications" USING btree ("email");
--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "mentorship_applications_status_idx" ON "mentorship_applications" USING btree ("status");
--> statement-breakpoint
INSERT INTO "mentorship_topics" ("category", "title", "description", "audience", "outcome", "sort_order") VALUES
('technical', 'Programming & web development', 'HTML, CSS, JavaScript, React, Next.js, Node.js, APIs, and databases.', 'Aspiring and growing developers', 'Build and ship a practical web project', 1),
('technical', 'AI & productivity', 'Prompt engineering, AI-assisted development, and useful workflows with modern tools.', 'Builders who want more leverage', 'Create a repeatable AI workflow', 2),
('technical', 'Developer growth', 'Git, portfolios, debugging, real-world projects, and career preparation.', 'Students and early-career developers', 'Turn scattered practice into visible progress', 3),
('business', 'Marketing & branding', 'Positioning, personal branding, content marketing, and customer acquisition.', 'Founders, freelancers, and creators', 'Clarify your message and next audience', 1),
('business', 'Sales & negotiation', 'Client communication, proposals, negotiation, and sustainable acquisition.', 'Independent professionals and founders', 'Lead a more confident client conversation', 2),
('business', 'Entrepreneurship', 'Idea validation, business models, product development, and startup execution.', 'People building something of their own', 'Choose a grounded next experiment', 3),
('business', 'Communication & leadership', 'Public speaking, persuasion, leadership, and professional communication.', 'Emerging leaders and collaborators', 'Communicate ideas with clarity', 4)
ON CONFLICT DO NOTHING;
