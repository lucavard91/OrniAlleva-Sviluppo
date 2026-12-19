alter table public.allevamenti add constraint allevamenti_user_id_auth_cascade_fkey foreign key (user_id) references auth.users(id) on delete cascade;
alter table public.valutazioni_ai add constraint valutazioni_ai_user_id_auth_cascade_fkey foreign key (user_id) references auth.users(id) on delete cascade;
alter table public.ob_subject_genotype_states add constraint ob_subject_genotype_states_user_id_auth_cascade_fkey foreign key (user_id) references auth.users(id) on delete cascade;
alter table public.ob_chat_support_messages drop constraint ob_chat_support_messages_sender_id_fkey, add constraint ob_chat_support_messages_sender_id_fkey foreign key (sender_id) references auth.users(id) on delete cascade;
