package tn.isgb.bookclub.model;

import jakarta.persistence.Entity;
import jakarta.persistence.Table;
import lombok.EqualsAndHashCode;
import lombok.ToString;

/** A registered reader. Its shared account fields are inherited from Utilisateur. */
@Entity
@Table(name = "lecteur")
@EqualsAndHashCode(callSuper = true)
@ToString(callSuper = true)
public class Lecteur extends Utilisateur {

    public Lecteur() {
    }
}
