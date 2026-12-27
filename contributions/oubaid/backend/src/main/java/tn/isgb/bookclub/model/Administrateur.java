package tn.isgb.bookclub.model;

import jakarta.persistence.Entity;
import jakarta.persistence.Table;
import lombok.EqualsAndHashCode;
import lombok.ToString;

/** An administrator account. Its privileges are implemented in the service layer later. */
@Entity
@Table(name = "administrateur")
@EqualsAndHashCode(callSuper = true)
@ToString(callSuper = true)
public class Administrateur extends Utilisateur {

    public Administrateur() {
    }
}
