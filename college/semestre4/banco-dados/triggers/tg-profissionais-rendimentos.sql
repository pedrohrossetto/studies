create or replace function atualizar_total_rendimentos()
returns trigger as $$
begin
    -- 1. INSERT ou UPDATE: recalcular total do profissional novo
    if tg_op in ('INSERT', 'UPDATE') then
        update profissionais
           set total_rendimentos = (select coalesce(sum(valor), 0)
                                      from agendas
                                     where id_profissional = new.id_profissional)
         where codigo = new.id_profissional;
    end if;

    -- 2. DELETE, ou UPDATE com troca de profissional: recalcular total do profissional antigo
    if tg_op = 'DELETE'
       or (tg_op = 'UPDATE' and old.id_profissional is distinct from new.id_profissional) then
        update profissionais
           set total_rendimentos = (select coalesce(sum(valor), 0)
                                      from agendas
                                     where id_profissional = old.id_profissional)
         where codigo = old.id_profissional;
    end if;

    return null; -- valor de retorno ignorado em gatilho AFTER
end;
$$ language plpgsql;

create trigger trg_atualizar_total_rendimentos
after insert or update or delete on agendas
for each row
execute function atualizar_total_rendimentos();
