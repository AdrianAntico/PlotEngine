\name{vi_select}
\alias{vi_select}
\title{Select supplied live entities}
\usage{vi_select(proxy, entities = character(), kind = c("node", "relationship", "group"), selected = TRUE, replace = FALSE)}
\arguments{\item{proxy}{A vi_proxy with supplied identities.}\item{entities}{Supplied key values, or a data frame for composite keys.}\item{kind}{Node, relationship or group.}\item{selected}{Select or unselect the entities.}\item{replace}{Clear earlier explicit selection first; empty entities with TRUE clears it.}}
\description{Selects through the shared live mechanism. Groups include their descendants across linked scenes and identity-enabled ordinary charts. Selected keys absent from a frame remain latent until present again; explicit clear removes this intent.}
\value{Proxy invisibly; vi_state reports actual active and latent identities.}
