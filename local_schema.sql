


SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;


CREATE SCHEMA IF NOT EXISTS "public";


ALTER SCHEMA "public" OWNER TO "pg_database_owner";


COMMENT ON SCHEMA "public" IS 'standard public schema';


SET default_tablespace = '';

SET default_table_access_method = "heap";


CREATE TABLE IF NOT EXISTS "public"."colors" (
    "highlight_color_id" bigint NOT NULL,
    "name" character varying NOT NULL,
    "hex_code" character varying,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."colors" OWNER TO "postgres";


CREATE SEQUENCE IF NOT EXISTS "public"."colors_highlight_color_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "public"."colors_highlight_color_id_seq" OWNER TO "postgres";


ALTER SEQUENCE "public"."colors_highlight_color_id_seq" OWNED BY "public"."colors"."highlight_color_id";



CREATE TABLE IF NOT EXISTS "public"."enrollment_form" (
    "enrollment_id" bigint NOT NULL,
    "name" character varying(120) NOT NULL,
    "email" character varying(254) NOT NULL,
    "university" character varying(160),
    "marketing_emails" boolean DEFAULT false NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."enrollment_form" OWNER TO "postgres";


CREATE SEQUENCE IF NOT EXISTS "public"."enrollment_form_enrollment_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "public"."enrollment_form_enrollment_id_seq" OWNER TO "postgres";


ALTER SEQUENCE "public"."enrollment_form_enrollment_id_seq" OWNED BY "public"."enrollment_form"."enrollment_id";



CREATE TABLE IF NOT EXISTS "public"."events" (
    "event_id" bigint NOT NULL,
    "schedule_id" bigint NOT NULL,
    "title" character varying NOT NULL,
    "description" "text",
    "start_at" timestamp with time zone NOT NULL,
    "end_at" timestamp with time zone NOT NULL,
    "color_id" bigint NOT NULL,
    "is_repeating" boolean NOT NULL,
    "repeat_pattern" character varying,
    "status" character varying NOT NULL,
    "created_by" bigint NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone
);


ALTER TABLE "public"."events" OWNER TO "postgres";


CREATE SEQUENCE IF NOT EXISTS "public"."events_event_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "public"."events_event_id_seq" OWNER TO "postgres";


ALTER SEQUENCE "public"."events_event_id_seq" OWNED BY "public"."events"."event_id";



CREATE TABLE IF NOT EXISTS "public"."group_members" (
    "group_member_id" bigint NOT NULL,
    "user_id" bigint NOT NULL,
    "group_id" bigint NOT NULL,
    "role_id" bigint NOT NULL,
    "joined_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "left_at" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."group_members" OWNER TO "postgres";


CREATE SEQUENCE IF NOT EXISTS "public"."group_members_group_member_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "public"."group_members_group_member_id_seq" OWNER TO "postgres";


ALTER SEQUENCE "public"."group_members_group_member_id_seq" OWNED BY "public"."group_members"."group_member_id";



CREATE TABLE IF NOT EXISTS "public"."groups" (
    "group_id" bigint NOT NULL,
    "name" character varying NOT NULL,
    "unique_uuid" character varying NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."groups" OWNER TO "postgres";


CREATE SEQUENCE IF NOT EXISTS "public"."groups_group_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "public"."groups_group_id_seq" OWNER TO "postgres";


ALTER SEQUENCE "public"."groups_group_id_seq" OWNED BY "public"."groups"."group_id";



CREATE TABLE IF NOT EXISTS "public"."invites" (
    "invite_id" bigint NOT NULL,
    "group_id" bigint NOT NULL,
    "assigned_role_id" bigint NOT NULL,
    "is_active" boolean NOT NULL,
    "invite_code" character varying NOT NULL,
    "max_uses" bigint,
    "current_uses" bigint NOT NULL,
    "created_by" bigint NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "expires_at" timestamp with time zone NOT NULL
);


ALTER TABLE "public"."invites" OWNER TO "postgres";


CREATE SEQUENCE IF NOT EXISTS "public"."invites_invite_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "public"."invites_invite_id_seq" OWNER TO "postgres";


ALTER SEQUENCE "public"."invites_invite_id_seq" OWNED BY "public"."invites"."invite_id";



CREATE TABLE IF NOT EXISTS "public"."notifications" (
    "notification_id" bigint NOT NULL,
    "event_id" bigint NOT NULL,
    "message" character varying NOT NULL,
    "destination" json NOT NULL,
    "created_by" bigint NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."notifications" OWNER TO "postgres";


CREATE SEQUENCE IF NOT EXISTS "public"."notifications_notification_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "public"."notifications_notification_id_seq" OWNER TO "postgres";


ALTER SEQUENCE "public"."notifications_notification_id_seq" OWNED BY "public"."notifications"."notification_id";



CREATE TABLE IF NOT EXISTS "public"."refresh_tokens" (
    "user_session_id" bigint NOT NULL,
    "user_id" bigint NOT NULL,
    "token_hash" character varying NOT NULL,
    "expire_at" timestamp with time zone NOT NULL,
    "is_revoked" boolean DEFAULT false NOT NULL,
    "is_active" boolean DEFAULT false NOT NULL,
    "device_name" character varying DEFAULT ''::character varying,
    "ip_address" character varying NOT NULL,
    "last_used_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."refresh_tokens" OWNER TO "postgres";


CREATE SEQUENCE IF NOT EXISTS "public"."refresh_tokens_user_session_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "public"."refresh_tokens_user_session_id_seq" OWNER TO "postgres";


ALTER SEQUENCE "public"."refresh_tokens_user_session_id_seq" OWNED BY "public"."refresh_tokens"."user_session_id";



CREATE TABLE IF NOT EXISTS "public"."roles" (
    "role_id" bigint NOT NULL,
    "name" character varying NOT NULL,
    "description" character varying,
    "can_manage_events" boolean,
    "can_invite_members" boolean,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL
);


ALTER TABLE "public"."roles" OWNER TO "postgres";


CREATE SEQUENCE IF NOT EXISTS "public"."roles_role_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "public"."roles_role_id_seq" OWNER TO "postgres";


ALTER SEQUENCE "public"."roles_role_id_seq" OWNED BY "public"."roles"."role_id";



CREATE TABLE IF NOT EXISTS "public"."schedules" (
    "schedule_id" bigint NOT NULL,
    "name" character varying NOT NULL,
    "description" character varying,
    "status" character varying NOT NULL,
    "group_id" character varying,
    "created_by" bigint NOT NULL,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "updated_at" timestamp with time zone DEFAULT "now"()
);


ALTER TABLE "public"."schedules" OWNER TO "postgres";


CREATE SEQUENCE IF NOT EXISTS "public"."schedules_schedule_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "public"."schedules_schedule_id_seq" OWNER TO "postgres";


ALTER SEQUENCE "public"."schedules_schedule_id_seq" OWNED BY "public"."schedules"."schedule_id";



CREATE TABLE IF NOT EXISTS "public"."users" (
    "user_id" bigint NOT NULL,
    "username" character varying NOT NULL,
    "name" character varying NOT NULL,
    "surname" character varying NOT NULL,
    "email" character varying NOT NULL,
    "hashed_password" character varying NOT NULL,
    "role_id" bigint DEFAULT 2 NOT NULL,
    "is_active" boolean DEFAULT false,
    "last_active" timestamp with time zone,
    "created_at" timestamp with time zone DEFAULT "now"() NOT NULL,
    "policy_agreement" boolean NOT NULL
);


ALTER TABLE "public"."users" OWNER TO "postgres";


CREATE SEQUENCE IF NOT EXISTS "public"."users_user_id_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE "public"."users_user_id_seq" OWNER TO "postgres";


ALTER SEQUENCE "public"."users_user_id_seq" OWNED BY "public"."users"."user_id";



ALTER TABLE ONLY "public"."colors" ALTER COLUMN "highlight_color_id" SET DEFAULT "nextval"('"public"."colors_highlight_color_id_seq"'::"regclass");



ALTER TABLE ONLY "public"."enrollment_form" ALTER COLUMN "enrollment_id" SET DEFAULT "nextval"('"public"."enrollment_form_enrollment_id_seq"'::"regclass");



ALTER TABLE ONLY "public"."events" ALTER COLUMN "event_id" SET DEFAULT "nextval"('"public"."events_event_id_seq"'::"regclass");



ALTER TABLE ONLY "public"."group_members" ALTER COLUMN "group_member_id" SET DEFAULT "nextval"('"public"."group_members_group_member_id_seq"'::"regclass");



ALTER TABLE ONLY "public"."groups" ALTER COLUMN "group_id" SET DEFAULT "nextval"('"public"."groups_group_id_seq"'::"regclass");



ALTER TABLE ONLY "public"."invites" ALTER COLUMN "invite_id" SET DEFAULT "nextval"('"public"."invites_invite_id_seq"'::"regclass");



ALTER TABLE ONLY "public"."notifications" ALTER COLUMN "notification_id" SET DEFAULT "nextval"('"public"."notifications_notification_id_seq"'::"regclass");



ALTER TABLE ONLY "public"."refresh_tokens" ALTER COLUMN "user_session_id" SET DEFAULT "nextval"('"public"."refresh_tokens_user_session_id_seq"'::"regclass");



ALTER TABLE ONLY "public"."roles" ALTER COLUMN "role_id" SET DEFAULT "nextval"('"public"."roles_role_id_seq"'::"regclass");



ALTER TABLE ONLY "public"."schedules" ALTER COLUMN "schedule_id" SET DEFAULT "nextval"('"public"."schedules_schedule_id_seq"'::"regclass");



ALTER TABLE ONLY "public"."users" ALTER COLUMN "user_id" SET DEFAULT "nextval"('"public"."users_user_id_seq"'::"regclass");



ALTER TABLE ONLY "public"."colors"
    ADD CONSTRAINT "colors_pkey" PRIMARY KEY ("highlight_color_id");



ALTER TABLE ONLY "public"."enrollment_form"
    ADD CONSTRAINT "enrollment_form_email_key" UNIQUE ("email");



ALTER TABLE ONLY "public"."enrollment_form"
    ADD CONSTRAINT "enrollment_form_pkey" PRIMARY KEY ("enrollment_id");



ALTER TABLE ONLY "public"."events"
    ADD CONSTRAINT "events_pkey" PRIMARY KEY ("event_id");



ALTER TABLE ONLY "public"."group_members"
    ADD CONSTRAINT "group_members_pkey" PRIMARY KEY ("group_member_id");



ALTER TABLE ONLY "public"."groups"
    ADD CONSTRAINT "groups_pkey" PRIMARY KEY ("group_id");



ALTER TABLE ONLY "public"."groups"
    ADD CONSTRAINT "groups_unique_uuid_key" UNIQUE ("unique_uuid");



ALTER TABLE ONLY "public"."invites"
    ADD CONSTRAINT "invites_invite_code_key" UNIQUE ("invite_code");



ALTER TABLE ONLY "public"."invites"
    ADD CONSTRAINT "invites_pkey" PRIMARY KEY ("invite_id");



ALTER TABLE ONLY "public"."notifications"
    ADD CONSTRAINT "notifications_pkey" PRIMARY KEY ("notification_id");



ALTER TABLE ONLY "public"."refresh_tokens"
    ADD CONSTRAINT "refresh_tokens_pkey" PRIMARY KEY ("user_session_id");



ALTER TABLE ONLY "public"."roles"
    ADD CONSTRAINT "roles_pkey" PRIMARY KEY ("role_id");



ALTER TABLE ONLY "public"."schedules"
    ADD CONSTRAINT "schedules_pkey" PRIMARY KEY ("schedule_id");



ALTER TABLE ONLY "public"."users"
    ADD CONSTRAINT "users_email_key" UNIQUE ("email");



ALTER TABLE ONLY "public"."users"
    ADD CONSTRAINT "users_pkey" PRIMARY KEY ("user_id");



ALTER TABLE ONLY "public"."events"
    ADD CONSTRAINT "events_color_id_fkey" FOREIGN KEY ("color_id") REFERENCES "public"."colors"("highlight_color_id");



ALTER TABLE ONLY "public"."events"
    ADD CONSTRAINT "events_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "public"."users"("user_id");



ALTER TABLE ONLY "public"."events"
    ADD CONSTRAINT "events_schedule_id_fkey" FOREIGN KEY ("schedule_id") REFERENCES "public"."schedules"("schedule_id") ON DELETE CASCADE;



ALTER TABLE ONLY "public"."group_members"
    ADD CONSTRAINT "group_members_group_id_fkey" FOREIGN KEY ("group_id") REFERENCES "public"."groups"("group_id");



ALTER TABLE ONLY "public"."group_members"
    ADD CONSTRAINT "group_members_role_id_fkey" FOREIGN KEY ("role_id") REFERENCES "public"."roles"("role_id");



ALTER TABLE ONLY "public"."group_members"
    ADD CONSTRAINT "group_members_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."users"("user_id");



ALTER TABLE ONLY "public"."invites"
    ADD CONSTRAINT "invites_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "public"."users"("user_id");



ALTER TABLE ONLY "public"."invites"
    ADD CONSTRAINT "invites_group_id_fkey" FOREIGN KEY ("group_id") REFERENCES "public"."groups"("group_id");



ALTER TABLE ONLY "public"."invites"
    ADD CONSTRAINT "invites_role_id_fkey" FOREIGN KEY ("assigned_role_id") REFERENCES "public"."roles"("role_id");



ALTER TABLE ONLY "public"."notifications"
    ADD CONSTRAINT "notifications_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "public"."users"("user_id");



ALTER TABLE ONLY "public"."notifications"
    ADD CONSTRAINT "notifications_event_id_fkey" FOREIGN KEY ("event_id") REFERENCES "public"."events"("event_id");



ALTER TABLE ONLY "public"."refresh_tokens"
    ADD CONSTRAINT "refresh_tokens_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."users"("user_id");



ALTER TABLE ONLY "public"."schedules"
    ADD CONSTRAINT "schedules_created_by_fkey" FOREIGN KEY ("created_by") REFERENCES "public"."users"("user_id");



ALTER TABLE ONLY "public"."schedules"
    ADD CONSTRAINT "schedules_group_id_fkey" FOREIGN KEY ("group_id") REFERENCES "public"."groups"("unique_uuid");



ALTER TABLE ONLY "public"."users"
    ADD CONSTRAINT "users_role_id_fkey" FOREIGN KEY ("role_id") REFERENCES "public"."roles"("role_id");



GRANT USAGE ON SCHEMA "public" TO "postgres";
GRANT USAGE ON SCHEMA "public" TO "anon";
GRANT USAGE ON SCHEMA "public" TO "authenticated";
GRANT USAGE ON SCHEMA "public" TO "service_role";



GRANT ALL ON TABLE "public"."colors" TO "anon";
GRANT ALL ON TABLE "public"."colors" TO "authenticated";
GRANT ALL ON TABLE "public"."colors" TO "service_role";



GRANT ALL ON SEQUENCE "public"."colors_highlight_color_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."colors_highlight_color_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."colors_highlight_color_id_seq" TO "service_role";



GRANT ALL ON TABLE "public"."enrollment_form" TO "anon";
GRANT ALL ON TABLE "public"."enrollment_form" TO "authenticated";
GRANT ALL ON TABLE "public"."enrollment_form" TO "service_role";



GRANT ALL ON SEQUENCE "public"."enrollment_form_enrollment_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."enrollment_form_enrollment_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."enrollment_form_enrollment_id_seq" TO "service_role";



GRANT ALL ON TABLE "public"."events" TO "anon";
GRANT ALL ON TABLE "public"."events" TO "authenticated";
GRANT ALL ON TABLE "public"."events" TO "service_role";



GRANT ALL ON SEQUENCE "public"."events_event_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."events_event_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."events_event_id_seq" TO "service_role";



GRANT ALL ON TABLE "public"."group_members" TO "anon";
GRANT ALL ON TABLE "public"."group_members" TO "authenticated";
GRANT ALL ON TABLE "public"."group_members" TO "service_role";



GRANT ALL ON SEQUENCE "public"."group_members_group_member_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."group_members_group_member_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."group_members_group_member_id_seq" TO "service_role";



GRANT ALL ON TABLE "public"."groups" TO "anon";
GRANT ALL ON TABLE "public"."groups" TO "authenticated";
GRANT ALL ON TABLE "public"."groups" TO "service_role";



GRANT ALL ON SEQUENCE "public"."groups_group_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."groups_group_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."groups_group_id_seq" TO "service_role";



GRANT ALL ON TABLE "public"."invites" TO "anon";
GRANT ALL ON TABLE "public"."invites" TO "authenticated";
GRANT ALL ON TABLE "public"."invites" TO "service_role";



GRANT ALL ON SEQUENCE "public"."invites_invite_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."invites_invite_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."invites_invite_id_seq" TO "service_role";



GRANT ALL ON TABLE "public"."notifications" TO "anon";
GRANT ALL ON TABLE "public"."notifications" TO "authenticated";
GRANT ALL ON TABLE "public"."notifications" TO "service_role";



GRANT ALL ON SEQUENCE "public"."notifications_notification_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."notifications_notification_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."notifications_notification_id_seq" TO "service_role";



GRANT ALL ON TABLE "public"."refresh_tokens" TO "anon";
GRANT ALL ON TABLE "public"."refresh_tokens" TO "authenticated";
GRANT ALL ON TABLE "public"."refresh_tokens" TO "service_role";



GRANT ALL ON SEQUENCE "public"."refresh_tokens_user_session_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."refresh_tokens_user_session_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."refresh_tokens_user_session_id_seq" TO "service_role";



GRANT ALL ON TABLE "public"."roles" TO "anon";
GRANT ALL ON TABLE "public"."roles" TO "authenticated";
GRANT ALL ON TABLE "public"."roles" TO "service_role";



GRANT ALL ON SEQUENCE "public"."roles_role_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."roles_role_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."roles_role_id_seq" TO "service_role";



GRANT ALL ON TABLE "public"."schedules" TO "anon";
GRANT ALL ON TABLE "public"."schedules" TO "authenticated";
GRANT ALL ON TABLE "public"."schedules" TO "service_role";



GRANT ALL ON SEQUENCE "public"."schedules_schedule_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."schedules_schedule_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."schedules_schedule_id_seq" TO "service_role";



GRANT ALL ON TABLE "public"."users" TO "anon";
GRANT ALL ON TABLE "public"."users" TO "authenticated";
GRANT ALL ON TABLE "public"."users" TO "service_role";



GRANT ALL ON SEQUENCE "public"."users_user_id_seq" TO "anon";
GRANT ALL ON SEQUENCE "public"."users_user_id_seq" TO "authenticated";
GRANT ALL ON SEQUENCE "public"."users_user_id_seq" TO "service_role";



ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "service_role";






ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "anon";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "service_role";







