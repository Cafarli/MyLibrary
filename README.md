# Kitabxanam

Şəxsi 3D kitabxana: oxuduğum, oxumaq istədiyim və indi oxuduğum kitablar, illik hədəf, statistika və rəflərdə suvenirlər.

- Sayt: GitHub Pages (`index.html` tək fayldır, quraşdırma tələb etmir)
- Məlumatlar: Supabase (`books` və `settings` cədvəlləri, üz qabıqları `covers` storage bucket-ində)
- Giriş: email + şifrə (Supabase Auth). Hər istifadəçi yalnız öz kitablarını görür (Row Level Security).

## Quraşdırma

1. Supabase → SQL Editor-də cədvəlləri və qaydaları yaradın (`supabase.sql` faylı).
2. Supabase → Authentication → URL Configuration:
   - **Site URL**: saytın GitHub Pages linki
   - **Redirect URLs**: eyni link
3. GitHub → Settings → Pages → Source: `Deploy from a branch`, Branch: `main`, qovluq: `/ (root)`.
4. Saytı açın, "Qeydiyyat" ilə hesab yaradın.
5. Qeydiyyatdan sonra Supabase → Authentication → Sign In / Providers bölməsində **"Allow new users to sign up"** seçimini söndürün ki, başqaları hesab aça bilməsin.

Saytdakı açar (`sb_publishable_...`) açıq istifadə üçündür. `service_role` / `secret` açarını heç vaxt bu fayla yazmayın.
