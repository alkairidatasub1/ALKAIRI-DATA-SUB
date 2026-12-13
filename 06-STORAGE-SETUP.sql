-- 06: Optional private receipt bucket. Do not store NIN/BVN documents in a public bucket.
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('private-receipts','private-receipts',false,5242880,array['application/pdf','image/png','image/jpeg'])
on conflict(id) do nothing;
create policy "customers read own receipt objects" on storage.objects for select to authenticated
using(bucket_id='private-receipts' and (storage.foldername(name))[1]=auth.uid()::text);
