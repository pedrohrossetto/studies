create or replace function autualizar_agenda()
returns trigger as $$
declare v_valor_hora numeric;
begin
-- 1. profissional nao informado: encerrar com erro
-- 2. buscar valor_hora do profissional informado
-- 3. profissional inexistente: encerrar com erro
-- 4. valor_hora nulo: encerrar com erro
-- 5. INSERT ou UPDATE: new.valor recebe o valor_hora do profissional
-- 6. retornar new para gravar a linha

   if new.id_profissional is null then
      raise exception 'Profissional não informado para a agenda.';
   end if;

   select valor_hora into v_valor_hora
   from profissionais
   where id_profissional = new.id_profissional;

   if not found then
       raise exception 'Profissional nao existe';
   end if;

   if v_valor_hora is null then
      raise exception 'Valor hora não encontrado para o profissional.';
   end if;

   new.valor := v_valor_hora;

   return new;


end;
$$ language plpgsql;


create trigger trg_atualizar_valor_agenda
before insert or update on agendas
for each row
execute function atualizar_valor_agenda();
