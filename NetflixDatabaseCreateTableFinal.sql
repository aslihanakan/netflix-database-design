create table USERS (
    userid int identity(1,1) primary key,
    email varchar(100) not null,
    [password] varchar(255) not null,
    firstname varchar(60) not null,
    lastname varchar(100) not null,
    username varchar(70) not null,
    dateofbirth date not null,
    registrationdate datetime not null constraint df_users_registrationdate default (getdate()),
    country varchar(100) not null,
    gender char(1) not null,
    occupation varchar(200) not null constraint df_users_occupation default ('unknown'),
    constraint uq_users_email unique (email),
    constraint uq_users_username unique (username),
    constraint ck_users_gender check (gender in ('m','f')),
    constraint ck_users_dob check (dateofbirth <= cast(getdate() as date))
);
go

create table SUBSCRIPTION (
    userid int not null,
    startdatetime datetime not null
        constraint df_subscription_startdatetime default (getdate()),
    enddatetime datetime null,
    isactive bit not null
        constraint df_subscription_isactive default (1),
    planname varchar(50) not null,
    price decimal(7,2) not null,
    paymentmethod varchar(50) not null,

    constraint pk_subscription primary key (userid, startdatetime),

    constraint ck_subscription_dates
        check (enddatetime is null or enddatetime >= startdatetime),

    constraint ck_subscription_plan
        check (planname in ('basic','standard','premium')),

    constraint ck_subscription_paymentmethod
        check (paymentmethod in ('credit card','phone bill','gift card')),

    constraint ck_subscription_active_logic
        check (
            (isactive = 1 and enddatetime is null) or
            (isactive = 0 and enddatetime is not null)
        ),

    constraint fk_subscription_users foreign key (userid)
        references USERS(userid)
        on delete cascade
        on update cascade
);
go

create unique index uq_subscription_one_active
on SUBSCRIPTION(userid)
where isactive = 1;
go


create table PROFILES (
    userid int not null,
    nickname varchar(50) not null,
    isadult bit not null constraint df_profiles_isadult default (1),
    chosenlanguage varchar(50) null,
    createdat datetime not null constraint df_profiles_createdat default (getdate()),
    constraint pk_profiles primary key (userid, nickname),
    constraint ck_profiles_isadult check (isadult in (0,1)),
    constraint fk_profiles_users foreign key (userid)
        references USERS(userid)
        on delete cascade
        on update cascade
);
go

alter table PROFILES
add dateofbirth date null;

create table CONTENT (
    contentid int identity(1,1) not null,
    contentname varchar(100) not null,
    releaseyear int not null,
    genrename varchar(50) null,
    contenttype varchar(20) not null,
    director varchar(100) null,
    minage int not null,
    productioncountry varchar(100) null,
    constraint pk_content primary key (contentid),
    constraint uq_content_name_year unique (contentname, releaseyear),
    constraint ck_content_releaseyear_reasonable check (releaseyear between 1888 and year(getdate()) + 1),
    constraint ck_content_minage check (minage in (5,7,10,13,16,18)),
    constraint ck_content_contenttype check (contenttype in ('movie','series')),
    constraint ck_content_genrename check (
        genrename in ('action','drama','comedy','thriller','sci-fi','crime','romance','horror','fantasy','animation')
        or genrename is null
    )
);
go

create table CONTENT_AVAILABILITY_COUNTRY (
    contentid int not null,
    country varchar(100) not null,
    constraint pk_content_availability_country primary key (contentid, country),
    constraint fk_cac_content foreign key (contentid)
        references CONTENT(contentid)
        on delete cascade
        on update cascade
);
go

create table ACTOR (
    actorid int identity(1,1) primary key,
    actorname varchar(60) not null,
    actorsurname varchar(60) not null
);
go

create table CONTENT_ACTOR (
    contentid int not null,
    actorid int not null,
    rolename varchar(100) null,
    constraint pk_content_actor primary key (contentid, actorid),
    constraint fk_content_actor_content foreign key (contentid)
        references CONTENT(contentid)
        on delete cascade
        on update cascade,
    constraint fk_content_actor_actor foreign key (actorid)
        references ACTOR(actorid)
        on delete cascade
        on update cascade
);
go

create table MOVIES (
    contentid int not null,
    duration int not null,
    constraint pk_movies primary key (contentid),
    constraint ck_movies_duration check (duration > 0),
    constraint fk_movies_content foreign key (contentid)
        references CONTENT(contentid)
        on delete cascade
        on update cascade
);
go

create table SERIES (
    contentid int not null,
    totalseason int null,
    isongoing bit not null constraint df_series_isongoing default (1),
    enddate date null,
    constraint pk_series primary key (contentid),
    constraint ck_series_totalseason check (totalseason is null or totalseason >= 1),
    constraint ck_series_ongoing_enddate check (
        (isongoing = 1 and enddate is null) or
        (isongoing = 0 and enddate is not null)
    ),
    constraint fk_series_content foreign key (contentid)
        references CONTENT(contentid)
        on delete cascade
        on update cascade
);
go

create table SEASONS (
    contentid int not null,
    seasonnumber int not null,
    totalepisode int not null,
    releasedate date null,
    constraint pk_seasons primary key (contentid, seasonnumber),
    constraint fk_seasons_series foreign key (contentid)
        references SERIES(contentid)
        on delete cascade
        on update cascade,
    constraint ck_seasons_season_number check (seasonnumber >= 1),
    constraint ck_seasons_totalepisode check (totalepisode >= 1),
    constraint ck_seasons_releasedate check (releasedate is null or releasedate <= cast(getdate() as date))
);
go

CREATE TABLE EPISODES (
    contentid int not null,
    seasonnumber int not null,
    episodenumber int not null,
    duration int not null,

    CONSTRAINT pk_episodes PRIMARY KEY (contentid, seasonnumber, episodenumber),

    CONSTRAINT fk_episodes_seasons FOREIGN KEY (contentid, seasonnumber) REFERENCES SEASONS(contentid, seasonnumber)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT ck_episodes_episode_number CHECK (episodenumber >= 1),
    CONSTRAINT ck_episodes_duration CHECK (duration > 0)
);
GO


create table RATING (
    contentid int not null,
    userid int not null,
    nickname varchar(50) not null,
    ratingvalue int not null,
    constraint pk_rating primary key (userid, nickname, contentid),
    constraint ck_rating_ratingvalue check (ratingvalue between 1 and 3),
    constraint fk_rating_content foreign key (contentid)
        references CONTENT(contentid)
        on delete cascade
        on update cascade,
    constraint fk_rating_profiles foreign key (userid, nickname)
        references PROFILES(userid, nickname)
        on delete cascade
        on update cascade
);
go


create table WATCH_HISTORY (
    watchhistoryid bigint identity(1,1) primary key,
    userid int not null,
    nickname varchar(50) not null,
    contentid int not null,
    watchtype varchar(10) not null,
    seasonnumber int null,
    episodenumber int null,
    watched_minutes int not null,
    lastwatched datetime not null constraint df_watch_history_lastwatched default (getdate()),
    constraint ck_watch_history_watchtype check (watchtype in ('movie','episode')),
    constraint ck_watch_history_shape check (
        (watchtype = 'movie' and seasonnumber is null and episodenumber is null) or
        (watchtype = 'episode' and seasonnumber >= 1 and episodenumber >= 1)
    ),
    constraint fk_watch_history_profiles foreign key (userid, nickname)
        references PROFILES(userid, nickname)
        on delete cascade
        on update cascade,
    constraint fk_watch_history_content foreign key (contentid)
        references CONTENT(contentid)
        on delete cascade
        on update cascade
);
go

create unique index uq_wh_movie
on WATCH_HISTORY(userid, nickname, contentid)
where watchtype = 'movie';
go

create unique index uq_wh_episode
on WATCH_HISTORY(userid, nickname, contentid, seasonnumber, episodenumber)
where watchtype = 'episode';
go


create table WATCH_LIST (
    userid int not null,
    nickname varchar(50) not null,
    contentid int not null,
    addeddate datetime not null constraint df_watch_list_addeddate default (getdate()),
    constraint pk_watch_list primary key (userid, nickname, contentid),
    constraint fk_watch_list_profiles foreign key (userid, nickname)
        references PROFILES(userid, nickname)
        on delete cascade
        on update cascade,
    constraint fk_watch_list_content foreign key (contentid)
        references CONTENT(contentid)
        on delete cascade
        on update cascade
);
go
